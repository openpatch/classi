import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../shared/utils/grade_categories.dart';
import '../groups/group_repository.dart';
import '../lessons/lesson_support.dart';
import '../reviews/lesson_review_repository.dart';
import '../schedule/lesson_schedule.dart';
import '../schedule/lesson_slot_repository.dart';
import '../sessions/session_repository.dart';
import '../attendance/attendance_repository.dart';
import 'webuntis_lesson_day.dart';
import 'webuntis_link.dart';
import 'webuntis_models.dart';
import 'webuntis_service.dart';
import 'webuntis_timetable.dart';

final webUntisLessonSyncProvider = Provider<WebUntisLessonSync>(
  (ref) => WebUntisLessonSync(
    service: ref.watch(webUntisServiceProvider),
    database: ref.watch(databaseProvider),
  ),
);

/// What syncing a lesson does to it in Classi.
enum WebUntisLessonChange {
  /// Classi has no such lesson yet.
  create,

  /// Classi has the lesson and takes over what the register says.
  update,

  /// WebUntis cancelled the lesson, so it is marked as cancelled here too.
  cancel,

  /// The lesson is marked as cancelled in Classi, but WebUntis has it as
  /// taking place.
  reinstate,
}

typedef WebUntisLessonImport = ({
  WebUntisLessonChange change,
  int groupId,
  String groupName,
  WebUntisScheduledLesson lesson,
  String categoryId,
  String categoryName,

  /// The lesson Classi already has in this slot, which a sync updates with
  /// the register's topic and attendance instead of creating a new one.
  Session? existing,

  /// The WebUntis periods behind [lesson], whose registers are read when an
  /// existing lesson is updated.
  List<WebUntisPeriod> periods,
});

extension WebUntisLessonImportState on WebUntisLessonImport {
  bool get alreadyExists => existing != null;
}

typedef WebUntisLessonSyncResult = ({
  int added,
  int updated,
  int cancelled,
  int skipped,
});

typedef WebUntisLessonPreview = ({
  List<WebUntisLessonImport> lessons,
  int unmapped,
  bool hasLinkedGroups,
});

class WebUntisLessonSync {
  WebUntisLessonSync({required this._service, required AppDatabase database})
    : _database = database,
      _groups = GroupRepository(database),
      _slots = LessonSlotRepository(database),
      _sessions = SessionRepository(database),
      _attendance = AttendanceRepository(database),
      _reviews = LessonReviewRepository(database);

  final WebUntisService _service;
  final AppDatabase _database;
  final GroupRepository _groups;
  final LessonSlotRepository _slots;
  final SessionRepository _sessions;
  final AttendanceRepository _attendance;
  final LessonReviewRepository _reviews;

  Future<WebUntisLessonPreview> load({
    required DateTime start,
    required DateTime end,
    int? groupId,
    int? schoolYearId,
  }) async {
    final groups = groupId == null
        ? await _groups.watchActiveGroups(schoolYearId: schoolYearId).first
        : [?await _groups.watchGroup(groupId).first];
    final linked = <({Group group, WebUntisGroupLink link})>[
      for (final group in groups)
        if (group.archivedAt == null)
          if (WebUntisGroupLink.ofGroup(group) case final link?)
            (group: group, link: link),
    ];
    if (linked.isEmpty) {
      return (
        lessons: const <WebUntisLessonImport>[],
        unmapped: 0,
        hasLinkedGroups: false,
      );
    }

    final timetable = await _service.loadTimetable(
      start: start,
      end: end,
      link: linked.length == 1 ? linked.single.link : null,
    );
    final lessons = <WebUntisLessonImport>[];
    final existingByGroupAndDate = <(int, DateTime), List<Session>>{};
    final existing = await _sessions
        .watchSessionsInRange(start: start, end: end)
        .first;
    for (final session in existing) {
      existingByGroupAndDate
          .putIfAbsent((session.groupId, session.date), () => [])
          .add(session);
    }
    // (group, day, period) -> whether the lesson there is marked cancelled;
    // `false` stands for a written review, so the lesson was held.
    final reviews = {
      for (final review in await _reviews.watchAll().first)
        (review.groupId, review.date, review.periodStart): review.cancelled,
    };
    var unmapped = 0;
    for (final entry in linked) {
      final resolved = timetable.lessonsFor(
        link: entry.link,
        start: start,
        end: end,
      );
      unmapped += resolved.unmapped;
      final categories = gradableCategories(
        parseGradeCategories(entry.group.gradeCategoriesJson),
      );
      final fallback = categories.firstWhere(
        (category) => category.id == defaultGradeCategoryId,
        orElse: () => categories.first,
      );
      final slots = await _slots.slots(entry.group.id);
      for (final lesson in resolved.lessons) {
        // Adjacent WebUntis periods form one block, but Classi may have
        // separate lessons with different topics and attendance.
        final matches = [
          for (final session
              in existingByGroupAndDate[(entry.group.id, lesson.date)] ??
                  const <Session>[])
            if (_overlaps(session, lesson)) session,
        ];
        if (matches.isNotEmpty) {
          for (final session in matches) {
            final overlap = session.periodStart == 0
                ? lesson
                : (
                    date: lesson.date,
                    periodStart: max(session.periodStart, lesson.periodStart),
                    periodEnd: min(session.periodEnd, lesson.periodEnd),
                  );
            lessons.add((
              change:
                  reviews[(entry.group.id, lesson.date, session.periodStart)] ??
                      false
                  ? WebUntisLessonChange.reinstate
                  : WebUntisLessonChange.update,
              groupId: entry.group.id,
              groupName: entry.group.name,
              lesson: overlap,
              categoryId: session.categoryId,
              categoryName: session.categoryName,
              existing: session,
              periods: timetable.periodsOf(link: entry.link, lesson: overlap),
            ));
          }
          continue;
        }
        final slot = slots
            .where(
              (slot) =>
                  slot.weekday == lesson.date.weekday &&
                  slot.periodStart <= lesson.periodEnd &&
                  lesson.periodStart <= slot.periodEnd,
            )
            .firstOrNull;
        final category =
            categories
                .where((category) => category.id == slot?.categoryId)
                .firstOrNull ??
            fallback;
        final marked = [
          for (var p = lesson.periodStart; p <= lesson.periodEnd; p++)
            reviews[(entry.group.id, lesson.date, p)] ?? false,
        ].contains(true);
        lessons.add((
          change: marked
              ? WebUntisLessonChange.reinstate
              : WebUntisLessonChange.create,
          groupId: entry.group.id,
          groupName: entry.group.name,
          lesson: lesson,
          categoryId: category.id,
          categoryName: category.name,
          existing: null,
          periods: timetable.periodsOf(link: entry.link, lesson: lesson),
        ));
      }

      WebUntisLessonImport cancellation(
        WebUntisScheduledLesson lesson, {
        Session? session,
      }) => (
        change: WebUntisLessonChange.cancel,
        groupId: entry.group.id,
        groupName: entry.group.name,
        lesson: lesson,
        categoryId: session?.categoryId ?? fallback.id,
        categoryName: session?.categoryName ?? fallback.name,
        existing: session,
        periods: const [],
      );

      // Lessons in Classi that WebUntis cancelled. One the teacher already
      // reviewed was held, whatever WebUntis says.
      final seen = <(DateTime, int)>{};
      for (final session in existing) {
        if (session.groupId != entry.group.id) continue;
        final lesson = (
          date: normalizeLessonDate(session.date),
          periodStart: session.periodStart,
          periodEnd: max(session.periodStart, session.periodEnd),
        );
        // The same lesson can be recorded under several grade categories.
        if (!seen.add((lesson.date, lesson.periodStart))) continue;
        if (reviews.containsKey((
          entry.group.id,
          lesson.date,
          lesson.periodStart,
        ))) {
          continue;
        }
        if (timetable.isCancelled(link: entry.link, lesson: lesson)) {
          lessons.add(cancellation(lesson, session: session));
        }
      }

      // Cancelled lessons nobody planned yet are marked as well, so that
      // planning does not create them later on.
      final drafts = slots.isNotEmpty
          ? [for (final slot in slots) LessonSlotDraft.fromSlot(slot)]
          : inferSlotsFromSessions(
              await _sessions.sessionsForGroup(entry.group.id),
            );
      for (final block in timetable.cancelledLessonsFor(
        link: entry.link,
        start: start,
        end: end,
      )) {
        final candidates = drafts.isEmpty
            ? [block]
            : [
                for (final slot in drafts)
                  if (slot.weekday == block.date.weekday &&
                      slot.periodStart > 0 &&
                      slot.periodStart <= block.periodEnd &&
                      block.periodStart <= slot.periodEnd)
                    (
                      date: block.date,
                      periodStart: slot.periodStart,
                      periodEnd: slot.periodEnd,
                    ),
              ];
        for (final lesson in candidates) {
          final planned =
              existingByGroupAndDate[(entry.group.id, lesson.date)] ??
              const <Session>[];
          if (planned.any((session) => _overlaps(session, lesson)) ||
              reviews.containsKey((
                entry.group.id,
                lesson.date,
                lesson.periodStart,
              )) ||
              !timetable.isCancelled(link: entry.link, lesson: lesson) ||
              !seen.add((lesson.date, lesson.periodStart))) {
            continue;
          }
          lessons.add(cancellation(lesson));
        }
      }
    }
    lessons.sort((a, b) {
      final byDate = a.lesson.date.compareTo(b.lesson.date);
      if (byDate != 0) return byDate;
      final byPeriod = a.lesson.periodStart.compareTo(b.lesson.periodStart);
      if (byPeriod != 0) return byPeriod;
      return a.groupName.compareTo(b.groupName);
    });
    return (lessons: lessons, unmapped: unmapped, hasLinkedGroups: true);
  }

  /// Whether [session] covers any of [lesson]'s periods; a whole-day record
  /// covers every lesson of its day.
  static bool _overlaps(Session session, WebUntisScheduledLesson lesson) =>
      session.periodStart == 0 ||
      (session.periodStart <= lesson.periodEnd &&
          lesson.periodStart <= session.periodEnd);

  /// Marks the group's lessons between [start] and [end] that WebUntis
  /// cancelled and nobody planned yet, so that planning leaves them out.
  /// Lessons already in Classi are left to the sync, where the teacher sees
  /// them first. Does nothing without a connection or a linked group.
  Future<void> markUnplannedCancellations({
    required int groupId,
    required DateTime start,
    required DateTime end,
  }) async {
    if (await _service.connectionSettings() == null) return;
    final preview = await load(start: start, end: end, groupId: groupId);
    await _database.transaction(() async {
      for (final item in preview.lessons) {
        if (item.change == WebUntisLessonChange.cancel &&
            item.existing == null) {
          await _markCancelled(item);
        }
      }
    });
  }

  /// Whether WebUntis has the group's lesson on [date] as cancelled. `false`
  /// without a connection or a linked group.
  Future<bool> isCancelled({
    required int groupId,
    required DateTime date,
    required int periodStart,
    required int periodEnd,
  }) async {
    if (await _service.connectionSettings() == null) return false;
    final group = await _groups.watchGroup(groupId).first;
    final link = group == null ? null : WebUntisGroupLink.ofGroup(group);
    if (link == null) return false;
    final timetable = await _service.loadTimetable(
      start: date,
      end: date,
      link: link,
    );
    return timetable.isCancelled(
      link: link,
      lesson: (
        date: normalizeLessonDate(date),
        periodStart: periodStart,
        periodEnd: max(periodStart, periodEnd),
      ),
    );
  }

  /// Marks [item] as cancelled; returns whether it was not marked before. A
  /// review written meanwhile is kept, since marking would drop its answers.
  Future<bool> _markCancelled(WebUntisLessonImport item) async {
    final review = await _reviews.find(
      groupId: item.groupId,
      date: item.lesson.date,
      periodStart: item.lesson.periodStart,
    );
    if (review != null) return false;
    await _reviews.markCancelled(
      groupId: item.groupId,
      date: item.lesson.date,
      periodStart: item.lesson.periodStart,
    );
    return true;
  }

  /// Creates the new lessons among [lessons], then fills every lesson, new
  /// or existing, with what its WebUntis register says: the topic, when one
  /// was entered, and the attendance, once it was taken. Anything WebUntis
  /// has nothing for is left as it is.
  ///
  /// Lessons WebUntis cancelled are only marked as such: their topic, grades
  /// and attendance stay, and the mark can be taken back.
  Future<WebUntisLessonSyncResult> importLessons(
    List<WebUntisLessonImport> selected,
  ) async {
    final lessons = [
      for (final item in selected)
        if (item.change != WebUntisLessonChange.cancel) item,
    ];
    final toCreate = <int, List<WebUntisLessonImport>>{};
    for (final lesson in lessons) {
      if (lesson.existing == null) {
        toCreate.putIfAbsent(lesson.groupId, () => []).add(lesson);
      }
    }

    // Read the registers before writing anything, so a failing request
    // leaves the library untouched.
    final registers = await _service.loadRegisters([
      for (final item in lessons)
        for (final period in item.periods) period.id,
    ]);

    var added = 0;
    var updated = 0;
    var cancelled = 0;
    await _database.transaction(() async {
      for (final item in selected) {
        switch (item.change) {
          case WebUntisLessonChange.cancel:
            if (await _markCancelled(item)) cancelled++;
          case WebUntisLessonChange.reinstate:
            final start = item.existing?.periodStart ?? item.lesson.periodStart;
            await _reviews.clearCancelled(
              groupId: item.groupId,
              date: item.lesson.date,
              periodStart: start,
              periodEnd: item.existing == null ? item.lesson.periodEnd : start,
            );
          case WebUntisLessonChange.create || WebUntisLessonChange.update:
            break;
        }
      }

      for (final entry in toCreate.entries) {
        added += await _sessions.planLessons(
          groupId: entry.key,
          skipOverlapping: true,
          lessons: [
            for (final item in entry.value)
              (
                date: item.lesson.date,
                periodStart: item.lesson.periodStart,
                periodEnd: item.lesson.periodEnd,
                categoryId: item.categoryId,
                categoryName: item.categoryName,
                label: '',
              ),
          ],
        );
      }

      // Each item now has a lesson in Classi: the one it found, the one just
      // created, or one that already covered its periods. Several items can
      // share a lesson, such as two blocks on a day with a whole-day record.
      final targets =
          <int, ({Session session, List<WebUntisLessonImport> items})>{};
      for (final item in lessons) {
        final session = await _sessionFor(item);
        if (session == null) continue;
        (targets[session.id] ??= (session: session, items: [])).items.add(item);
      }

      final studentsByGroup = <int, List<Student>>{};
      for (final (:session, :items) in targets.values) {
        final periods =
            {
                for (final item in items)
                  for (final period in item.periods) period.id: period,
              }.values.toList()
              ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
        if (periods.isEmpty) continue;
        final students = studentsByGroup[session.groupId] ??=
            await (_database.select(
              _database.studentsTable,
            )..where((t) => t.groupId.equals(session.groupId))).get();
        final changed = await _applyRegisters(
          session,
          WebUntisLessonDay.fromRegisters(periods, registers),
          students,
        );
        // A lesson just created counts as added, whatever it was filled with.
        updated += items
            .where(
              (item) =>
                  item.existing != null &&
                  (changed || item.change == WebUntisLessonChange.reinstate),
            )
            .length;
      }
    });
    await _service.markSynced();
    return (
      added: added,
      updated: updated,
      cancelled: cancelled,
      skipped: selected.length - added - updated - cancelled,
    );
  }

  /// The lesson in Classi that [item] stands for, read fresh: the same
  /// group and day, and a whole-day record or one overlapping its periods.
  Future<Session?> _sessionFor(WebUntisLessonImport item) async {
    if (item.existing case final existing?) {
      final current = await (_database.select(
        _database.sessionsTable,
      )..where((t) => t.id.equals(existing.id))).getSingleOrNull();
      if (current != null) return current;
    }
    final lesson = item.lesson;
    final candidates =
        await (_database.select(_database.sessionsTable)
              ..where((t) => t.groupId.equals(item.groupId))
              ..where((t) => t.date.equals(normalizeLessonDate(lesson.date)))
              ..orderBy([(t) => OrderingTerm.desc(t.periodStart)]))
            .get();
    return candidates
        .where((session) => _overlaps(session, lesson))
        .firstOrNull;
  }

  /// Takes [day]'s topic and attendance over into [session]; returns whether
  /// anything changed.
  Future<bool> _applyRegisters(
    Session session,
    WebUntisLessonDay day,
    List<Student> students,
  ) async {
    var changed = false;
    if (day.topics.isNotEmpty) {
      final topic = webUntisTopicAsLessonTopic(day.topics);
      if (topic.isNotEmpty && topic != session.label.trim()) {
        await _sessions.updateSession(
          id: session.id,
          label: topic,
          description: session.description,
        );
        changed = true;
      }
    }

    if (!day.attendanceTaken) return changed;
    final attendance = webUntisAttendanceForGroup(day, students);
    if (attendance.linkedStudentIds.isEmpty) return changed;
    final logs =
        await (_database.select(_database.attendanceLogsTable)
              ..where((t) => t.studentId.isIn(attendance.linkedStudentIds))
              ..where((t) => t.date.equals(normalizeLessonDate(session.date)))
              ..where((t) => t.periodStart.equals(session.periodStart)))
            .get();
    final absent = {
      for (final log in logs)
        if (log.isAbsent) log.studentId,
    };
    if (webUntisAttendanceMatches(
      attendance,
      absentStudents: absent,
      excusedStudents: {
        for (final log in logs)
          if (log.isAbsent && log.isExcused) log.studentId,
      },
      lateStudents: {
        for (final log in logs)
          if (!log.isAbsent && log.isLate) log.studentId,
      },
      activityStudents: {
        for (final log in logs)
          if (log.isAbsent && log.isActivity) log.studentId,
      },
      examStudents: {
        for (final log in logs)
          if (log.isAbsent && log.isActivity && log.isExam) log.studentId,
      },
    )) {
      return changed;
    }
    await _attendance.applyAttendanceForDate(
      date: session.date,
      periodStart: session.periodStart,
      studentIds: attendance.linkedStudentIds,
      absences: attendance.absences,
      late: attendance.late,
      activity: attendance.activity,
      exam: attendance.exam,
    );
    return true;
  }
}
