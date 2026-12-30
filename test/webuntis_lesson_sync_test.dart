import 'package:classi/core/database/app_database.dart';
import 'package:classi/features/attendance/attendance_repository.dart';
import 'package:classi/core/security/key_service.dart';
import 'package:classi/core/storage/database_path_service.dart';
import 'package:classi/features/groups/group_repository.dart';
import 'package:classi/features/reviews/lesson_review.dart';
import 'package:classi/features/reviews/lesson_review_repository.dart';
import 'package:classi/features/schedule/lesson_schedule.dart';
import 'package:classi/features/schedule/lesson_slot_repository.dart';
import 'package:classi/features/sessions/session_repository.dart';
import 'package:classi/features/students/student_repository.dart';
import 'package:classi/features/webuntis/webuntis_lesson_sync.dart';
import 'package:classi/features/webuntis/webuntis_link.dart';
import 'package:classi/features/webuntis/webuntis_models.dart';
import 'package:classi/features/webuntis/webuntis_service.dart';
import 'package:classi/features/webuntis/webuntis_settings_service.dart';
import 'package:classi/features/webuntis/webuntis_timetable.dart';
import 'package:classi/shared/utils/formatting.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final _monday = DateTime(2026, 10, 5);
const _grid = WebUntisTimeGrid({
  DateTime.monday: [
    (start: 480, end: 525),
    (start: 530, end: 575),
    (start: 590, end: 635),
    (start: 640, end: 685),
    (start: 700, end: 745),
  ],
});

WebUntisPeriod _period({
  int id = 1,
  int lessonId = 50,
  int start = 480,
  int end = 525,
  bool cancelled = false,
  DateTime? date,
}) {
  final day = date ?? _monday;
  return WebUntisPeriod(
    id: id,
    lessonId: lessonId,
    startDateTime: DateTime(
      day.year,
      day.month,
      day.day,
      start ~/ 60,
      start % 60,
    ),
    endDateTime: DateTime(day.year, day.month, day.day, end ~/ 60, end % 60),
    elements: const [
      WebUntisPeriodElement(type: WebUntisElementType.klasse, id: 11),
    ],
    cancelled: cancelled,
  );
}

WebUntisPeriodData _register(
  int id, {
  String? topic,
  Map<int, bool> absent = const {},
  bool checked = true,
}) => WebUntisPeriodData(
  ttId: id,
  absenceChecked: checked,
  studentIds: const [901, 902],
  topic: topic,
  absences: [
    for (final MapEntry(key: studentId, value: excused) in absent.entries)
      WebUntisAbsence(
        id: studentId,
        studentId: studentId,
        klasseId: 11,
        startDateTime: DateTime(_monday.year, _monday.month, _monday.day, 7),
        endDateTime: DateTime(_monday.year, _monday.month, _monday.day, 16),
        excused: excused,
        absenceReason: '',
        text: '',
      ),
  ],
);

class _FakeService extends WebUntisService {
  _FakeService()
    : super(
        keyService: KeyService(),
        databasePathService: DatabasePathService(),
        settingsService: WebUntisSettingsService(),
      );

  WebUntisTimetable timetable = WebUntisTimetable(periods: [], timeGrid: _grid);
  int loads = 0;
  int syncs = 0;

  @override
  Future<WebUntisTimetable> loadTimetable({
    required DateTime start,
    required DateTime end,
    WebUntisGroupLink? link,
  }) async {
    loads++;
    return timetable;
  }

  Map<int, WebUntisPeriodData> registers = {};
  final requestedRegisters = <int>[];

  @override
  Future<Map<int, WebUntisPeriodData>> loadRegisters(
    Iterable<int> periodIds,
  ) async {
    requestedRegisters.addAll(periodIds);
    return {for (final id in periodIds) id: ?registers[id]};
  }

  @override
  Future<void> markSynced() async => syncs++;

  bool connected = true;

  @override
  Future<WebUntisConnectionSettings?> connectionSettings() async => connected
      ? const WebUntisConnectionSettings(
          server: 'example.webuntis.com',
          school: 'School',
          username: 'Teacher',
        )
      : null;
}

void main() {
  group('WebUntisTimetable', () {
    test('joins adjacent periods, deduplicates and keeps separate blocks', () {
      final timetable = WebUntisTimetable(
        periods: [
          _period(start: 700, end: 745),
          _period(start: 530, end: 575),
          _period(),
          _period(id: 2),
        ],
        timeGrid: _grid,
      );
      final result = timetable.lessonsFor(
        link: const WebUntisGroupLink.course({50}),
        start: _monday,
        end: _monday,
      );
      expect(result.lessons, [
        (date: _monday, periodStart: 1, periodEnd: 2),
        (date: _monday, periodStart: 5, periodEnd: 5),
      ]);
      expect(result.unmapped, 0);
    });

    test(
      'maps a double period and excludes cancelled, unrelated and old lessons',
      () {
        final result =
            WebUntisTimetable(
              periods: [
                _period(end: 575),
                _period(start: 590, end: 635, cancelled: true),
                _period(start: 640, end: 685, lessonId: 99),
                _period(date: DateTime(2026, 9, 28)),
              ],
              timeGrid: _grid,
            ).lessonsFor(
              link: const WebUntisGroupLink.course({50}),
              start: _monday,
              end: _monday,
            );
        expect(result.lessons, [(date: _monday, periodStart: 1, periodEnd: 2)]);
      },
    );

    test('reports missing bell times without inventing period numbers', () {
      final result =
          WebUntisTimetable(
            periods: [_period()],
            timeGrid: const WebUntisTimeGrid({}),
          ).lessonsFor(
            link: const WebUntisGroupLink.klasse(11),
            start: _monday,
            end: _monday,
          );
      expect(result.lessons, isEmpty);
      expect(result.unmapped, 1);
    });

    test('rejects backwards times and lessons outside the bell times', () {
      final result =
          WebUntisTimetable(
            periods: [_period(end: 470), _period(start: 900, end: 945)],
            timeGrid: _grid,
          ).lessonsFor(
            link: const WebUntisGroupLink.klasse(11),
            start: _monday,
            end: _monday,
          );
      expect(result.lessons, isEmpty);
      expect(result.unmapped, 2);
    });
  });

  group('WebUntisLessonSync', () {
    late AppDatabase database;
    late GroupRepository groups;
    late LessonSlotRepository slots;
    late SessionRepository sessions;
    late _FakeService service;
    late StudentRepository students;
    late AttendanceRepository attendance;
    late WebUntisLessonSync sync;
    late int groupId;

    setUp(() async {
      database = AppDatabase.test(NativeDatabase.memory());
      groups = GroupRepository(database);
      slots = LessonSlotRepository(database);
      sessions = SessionRepository(database);
      students = StudentRepository(database);
      attendance = AttendanceRepository(database);
      service = _FakeService();
      sync = WebUntisLessonSync(service: service, database: database);
      groupId = await groups.createGroup(
        name: 'Maths 10a',
        gradeScale: defaultGradeScaleEntries,
        webuntisLessonIds: '50',
        schoolYearId: 1,
      );
      service.timetable = WebUntisTimetable(
        periods: [_period(), _period(id: 2, start: 530, end: 575)],
        timeGrid: _grid,
      );
    });

    tearDown(() => database.close());

    test(
      'previews without writing, then imports once with the slot category',
      () async {
        await slots.replaceSlots(
          groupId: groupId,
          drafts: const [
            LessonSlotDraft(
              weekday: DateTime.monday,
              periodStart: 1,
              periodEnd: 2,
              categoryId: 'klassenarbeit',
            ),
          ],
        );
        final preview = await sync.load(
          start: _monday,
          end: _monday,
          groupId: groupId,
        );
        expect(await sessions.sessionsForGroup(groupId), isEmpty);
        expect(preview.lessons.single.categoryId, 'klassenarbeit');
        expect(preview.lessons.single.alreadyExists, isFalse);
        expect(await sync.importLessons(preview.lessons), (
          added: 1,
          updated: 0,
          cancelled: 0,
          skipped: 0,
        ));
        final imported = (await sessions.sessionsForGroup(groupId)).single;
        expect((imported.periodStart, imported.periodEnd), (1, 2));
        expect(await sync.importLessons(preview.lessons), (
          added: 0,
          updated: 0,
          cancelled: 0,
          skipped: 1,
        ));
        expect(await sessions.sessionsForGroup(groupId), hasLength(1));
        final repeatedPreview = await sync.load(
          start: _monday,
          end: _monday,
          groupId: groupId,
        );
        expect(repeatedPreview.lessons.single.alreadyExists, isTrue);
        expect(service.syncs, 2);
      },
    );

    test(
      'keeps overlapping local lessons in another category and their notes',
      () async {
        final local = await sessions.upsertSession(
          groupId: groupId,
          date: _monday,
          periodStart: 2,
          periodEnd: 2,
          categoryId: 'klassenarbeit',
          categoryName: 'Exam',
          label: 'Fractions test',
          description: 'Keep this record',
        );
        final preview = await sync.load(
          start: _monday,
          end: _monday,
          groupId: groupId,
        );
        expect(await sync.importLessons(preview.lessons), (
          added: 0,
          updated: 0,
          cancelled: 0,
          skipped: 1,
        ));
        expect(preview.lessons.single.alreadyExists, isTrue);
        expect((await sessions.sessionsForGroup(groupId)).single, local);
      },
    );

    test(
      'only marks existing lessons in the same group, date and periods',
      () async {
        await sessions.upsertSession(
          groupId: groupId,
          date: _monday,
          categoryId: 'klassenarbeit',
          categoryName: 'Exam',
          periodStart: 1,
          periodEnd: 2,
        );
        final otherGroup = await groups.createGroup(
          name: 'History 10a',
          gradeScale: defaultGradeScaleEntries,
          webuntisLessonIds: '60',
          schoolYearId: 1,
        );
        final next = DateTime(2026, 10, 12);
        service.timetable = WebUntisTimetable(
          periods: [
            _period(),
            _period(start: 700, end: 745),
            _period(date: next),
            _period(lessonId: 60),
          ],
          timeGrid: _grid,
        );
        final preview = await sync.load(
          start: _monday,
          end: next,
          schoolYearId: 1,
        );
        expect(
          preview.lessons.map(
            (item) => (
              item.groupId,
              item.lesson.date,
              item.lesson.periodStart,
              item.alreadyExists,
            ),
          ),
          [
            (otherGroup, _monday, 1, false),
            (groupId, _monday, 1, true),
            (groupId, _monday, 5, false),
            (groupId, next, 1, false),
          ],
        );
        expect(await sync.importLessons(preview.lessons), (
          added: 3,
          updated: 0,
          cancelled: 0,
          skipped: 1,
        ));
      },
    );

    test('keeps whole-day local records and imports other days', () async {
      await sessions.upsertSession(
        groupId: groupId,
        date: _monday,
        categoryId: 'klassenarbeit',
        categoryName: 'Exam',
      );
      final next = DateTime(2026, 10, 12);
      service.timetable = WebUntisTimetable(
        periods: [
          _period(),
          _period(date: next),
        ],
        timeGrid: _grid,
      );
      final preview = await sync.load(
        start: _monday,
        end: next,
        groupId: groupId,
      );
      expect(preview.lessons.map((item) => item.alreadyExists), [true, false]);
      expect(await sync.importLessons(preview.lessons), (
        added: 1,
        updated: 0,
        cancelled: 0,
        skipped: 1,
      ));
      expect(await sessions.sessionsForGroup(groupId), hasLength(2));
    });

    test(
      'timetable sync filters archived, unlinked and other-year groups',
      () async {
        final archived = await groups.createGroup(
          name: 'Archived',
          gradeScale: defaultGradeScaleEntries,
          webuntisLessonIds: '50',
          schoolYearId: 1,
        );
        await groups.archiveGroup(archived);
        await groups.createGroup(
          name: 'Other year',
          gradeScale: defaultGradeScaleEntries,
          webuntisLessonIds: '50',
          schoolYearId: 2,
        );
        await groups.createGroup(
          name: 'Unlinked',
          gradeScale: defaultGradeScaleEntries,
        );
        final preview = await sync.load(
          start: _monday,
          end: _monday,
          schoolYearId: 1,
        );
        expect(preview.lessons.single.groupId, groupId);
        expect(service.loads, 1);
      },
    );

    test('imports all linked groups using one timetable request', () async {
      final otherGroup = await groups.createGroup(
        name: 'History 10a',
        gradeScale: defaultGradeScaleEntries,
        webuntisLessonIds: '60',
        schoolYearId: 1,
      );
      service.timetable = WebUntisTimetable(
        periods: [_period(), _period(lessonId: 60, start: 700, end: 745)],
        timeGrid: _grid,
      );
      final preview = await sync.load(
        start: _monday,
        end: _monday,
        schoolYearId: 1,
      );
      expect(preview.lessons.map((lesson) => lesson.groupId), [
        groupId,
        otherGroup,
      ]);
      expect(service.loads, 1);
      expect(await sync.importLessons(preview.lessons), (
        added: 2,
        updated: 0,
        cancelled: 0,
        skipped: 0,
      ));
      expect(await sessions.sessionsForGroup(groupId), hasLength(1));
      expect(
        (await sessions.sessionsForGroup(otherGroup)).single.periodStart,
        5,
      );
    });

    test('rolls back the entire import if one group cannot be saved', () async {
      await database.customStatement('PRAGMA foreign_keys = ON');
      final preview = await sync.load(
        start: _monday,
        end: _monday,
        groupId: groupId,
      );
      final valid = preview.lessons.single;
      final invalid = (
        change: valid.change,
        groupId: 99999,
        groupName: 'Deleted group',
        lesson: valid.lesson,
        categoryId: valid.categoryId,
        categoryName: valid.categoryName,
        existing: null,
        periods: valid.periods,
      );
      await expectLater(
        sync.importLessons([valid, invalid]),
        throwsA(anything),
      );
      expect(await sessions.sessionsForGroup(groupId), isEmpty);
      expect(service.syncs, 0);
    });

    test(
      'syncs adjacent existing lessons separately in the lesson table',
      () async {
        final ada = await students.addStudent(
          groupId: groupId,
          firstName: 'Ada',
          lastName: 'Lovelace',
        );
        await (database.update(database.studentsTable)
              ..where((t) => t.id.equals(ada)))
            .write(const StudentsTableCompanion(webuntisStudentId: Value(901)));
        for (final period in [1, 2]) {
          await sessions.upsertSession(
            groupId: groupId,
            date: _monday,
            periodStart: period,
            categoryId: 'sonstige-mitarbeit',
            categoryName: 'Participation',
            description: 'Note $period',
          );
        }
        service.registers = {
          1: _register(1, topic: 'Addition'),
          2: _register(2, topic: 'Subtraction', absent: {901: false}),
        };

        final preview = await sync.load(
          start: _monday,
          end: _monday,
          groupId: groupId,
        );
        expect(await sync.importLessons(preview.lessons), (
          added: 0,
          updated: 2,
          cancelled: 0,
          skipped: 0,
        ));
        final rows = await sessions.watchGroupSessionSummaries(groupId).first;
        expect(
          rows.map(
            (row) => (
              row.session.periodStart,
              row.session.label,
              row.session.description,
              row.attendancePercent,
            ),
          ),
          [(1, 'Addition', 'Note 1', 100.0), (2, 'Subtraction', 'Note 2', 0.0)],
        );
      },
    );

    test(
      'matches a register spanning two periods to the second period',
      () async {
        await sessions.upsertSession(
          groupId: groupId,
          date: _monday,
          periodStart: 2,
          categoryId: 'sonstige-mitarbeit',
          categoryName: 'Participation',
        );
        service.timetable = WebUntisTimetable(
          periods: [_period(end: 575)],
          timeGrid: _grid,
        );
        service.registers = {1: _register(1, topic: 'Addition')};

        final preview = await sync.load(
          start: _monday,
          end: _monday,
          groupId: groupId,
        );
        expect(preview.lessons.single.lesson.periodStart, 2);
        expect((await sync.importLessons(preview.lessons)).updated, 1);
        expect(
          (await sessions.sessionsForGroup(groupId)).single.label,
          'Addition',
        );
      },
    );

    test('updates an existing lesson with its topic and attendance', () async {
      final ada = await students.addStudent(
        groupId: groupId,
        firstName: 'Ada',
        lastName: 'Lovelace',
      );
      final alan = await students.addStudent(
        groupId: groupId,
        firstName: 'Alan',
        lastName: 'Turing',
      );
      await (database.update(database.studentsTable)
            ..where((t) => t.id.equals(ada)))
          .write(const StudentsTableCompanion(webuntisStudentId: Value(901)));
      await (database.update(database.studentsTable)
            ..where((t) => t.id.equals(alan)))
          .write(const StudentsTableCompanion(webuntisStudentId: Value(902)));
      // Alan was marked absent by mistake; WebUntis says only Ada was.
      await attendance.applyAttendanceForDate(
        date: _monday,
        periodStart: 1,
        studentIds: {alan},
        absences: {alan: false},
      );
      final local = await sessions.upsertSession(
        groupId: groupId,
        date: _monday,
        periodStart: 1,
        periodEnd: 2,
        categoryId: 'sonstige-mitarbeit',
        categoryName: 'Participation',
        label: '',
        description: 'Keep this note',
      );
      service.registers = {
        1: _register(1, topic: 'Fractions\nadding', absent: {901: true}),
        2: _register(2, topic: 'Fractions\nadding'),
      };

      final preview = await sync.load(
        start: _monday,
        end: _monday,
        groupId: groupId,
      );
      expect(preview.lessons.single.existing?.id, local.id);
      expect(preview.lessons.single.periods.map((period) => period.id), [1, 2]);
      expect(await sync.importLessons(preview.lessons), (
        added: 0,
        updated: 1,
        cancelled: 0,
        skipped: 0,
      ));
      final updated = (await sessions.sessionsForGroup(groupId)).single;
      expect(updated.label, 'Fractions adding');
      expect(updated.description, 'Keep this note');
      expect(
        await attendance
            .watchGroupSelections(
              groupId: groupId,
              date: _monday,
              periodStart: 1,
            )
            .first,
        {ada},
      );
      expect(
        await attendance
            .watchExcusedSelections(
              groupId: groupId,
              date: _monday,
              periodStart: 1,
            )
            .first,
        {ada},
      );

      // A second sync finds nothing new.
      expect(await sync.importLessons(preview.lessons), (
        added: 0,
        updated: 0,
        cancelled: 0,
        skipped: 1,
      ));
      expect(service.syncs, 2);
    });

    test(
      'keeps the local topic and attendance when WebUntis has none',
      () async {
        final alan = await students.addStudent(
          groupId: groupId,
          firstName: 'Alan',
          lastName: 'Turing',
        );
        await (database.update(database.studentsTable)
              ..where((t) => t.id.equals(alan)))
            .write(const StudentsTableCompanion(webuntisStudentId: Value(902)));
        await attendance.applyAttendanceForDate(
          date: _monday,
          periodStart: 1,
          studentIds: {alan},
          absences: {alan: false},
        );
        await sessions.upsertSession(
          groupId: groupId,
          date: _monday,
          periodStart: 1,
          periodEnd: 2,
          categoryId: 'sonstige-mitarbeit',
          categoryName: 'Participation',
          label: 'My own topic',
        );
        service.registers = {1: _register(1, checked: false)};
        final preview = await sync.load(
          start: _monday,
          end: _monday,
          groupId: groupId,
        );
        expect(await sync.importLessons(preview.lessons), (
          added: 0,
          updated: 0,
          cancelled: 0,
          skipped: 1,
        ));
        expect(
          (await sessions.sessionsForGroup(groupId)).single.label,
          'My own topic',
        );
        expect(
          await attendance
              .watchGroupSelections(
                groupId: groupId,
                date: _monday,
                periodStart: 1,
              )
              .first,
          {alan},
        );
      },
    );

    test(
      'fills a newly created lesson with its topic and attendance',
      () async {
        final ada = await students.addStudent(
          groupId: groupId,
          firstName: 'Ada',
          lastName: 'Lovelace',
        );
        await (database.update(database.studentsTable)
              ..where((t) => t.id.equals(ada)))
            .write(const StudentsTableCompanion(webuntisStudentId: Value(901)));
        service.registers = {
          1: _register(1, topic: 'Fractions', absent: {901: false}),
          2: _register(2, topic: 'Fractions'),
        };
        final preview = await sync.load(
          start: _monday,
          end: _monday,
          groupId: groupId,
        );
        expect(preview.lessons.single.alreadyExists, isFalse);
        expect(await sync.importLessons(preview.lessons), (
          added: 1,
          updated: 0,
          cancelled: 0,
          skipped: 0,
        ));
        expect(service.requestedRegisters, containsAll([1, 2]));
        final created = (await sessions.sessionsForGroup(groupId)).single;
        expect(created.label, 'Fractions');
        expect(
          await attendance
              .watchGroupSelections(
                groupId: groupId,
                date: _monday,
                periodStart: created.periodStart,
              )
              .first,
          {ada},
        );
      },
    );

    test(
      'explains missing group links without requesting a timetable',
      () async {
        await groups.setWebUntisKlasseId(groupId: groupId, klasseId: null);
        final preview = await sync.load(
          start: _monday,
          end: _monday,
          groupId: groupId,
        );
        expect(preview.hasLinkedGroups, isFalse);
        expect(preview.lessons, isEmpty);
        expect(service.loads, 0);
      },
    );

    group('cancelled lessons', () {
      late LessonReviewRepository reviews;

      WebUntisTimetable timetable(List<WebUntisPeriod> periods) =>
          WebUntisTimetable(periods: periods, timeGrid: _grid);

      Future<Set<CancelledLesson>> marked() async =>
          cancelledLessons(await reviews.watchAll().first);

      Future<List<WebUntisLessonImport>> preview() async => (await sync.load(
        start: _monday,
        end: _monday,
        groupId: groupId,
      )).lessons;

      Future<Session> plan({int start = 1, int end = 2, String label = ''}) =>
          sessions.upsertSession(
            groupId: groupId,
            date: _monday,
            periodStart: start,
            periodEnd: end,
            categoryId: 'sonstige-mitarbeit',
            categoryName: 'Participation',
            label: label,
          );

      setUp(() {
        reviews = LessonReviewRepository(database);
        service.timetable = timetable([
          _period(cancelled: true),
          _period(id: 2, start: 530, end: 575, cancelled: true),
        ]);
      });

      test('a planned lesson is marked, not deleted, and only once', () async {
        final session = await plan(label: 'Prozentwert');
        final item = (await preview()).single;
        expect(item.change, WebUntisLessonChange.cancel);
        expect(item.existing?.id, session.id);
        expect(await marked(), isEmpty);

        final result = await sync.importLessons([item]);
        expect(result, (added: 0, updated: 0, cancelled: 1, skipped: 0));
        expect(await marked(), {(groupId, _monday, 1)});
        final kept = (await sessions.sessionsForGroup(groupId)).single;
        expect(kept.label, 'Prozentwert');
        expect(service.requestedRegisters, isEmpty);
        expect(await preview(), isEmpty);
      });

      test('a whole-day record is cancelled only with the whole day', () async {
        await plan(start: 0, end: 0);
        expect((await preview()).single.change, WebUntisLessonChange.cancel);
        service.timetable = timetable([
          _period(cancelled: true),
          _period(id: 2, start: 530, end: 575),
        ]);
        expect((await preview()).single.change, WebUntisLessonChange.update);
      });

      test('a half cancelled or replaced lesson still takes place', () async {
        await plan();
        service.timetable = timetable([
          _period(cancelled: true),
          _period(id: 2, start: 530, end: 575),
        ]);
        expect((await preview()).map((item) => item.change), [
          WebUntisLessonChange.update,
        ]);
        service.timetable = timetable([
          _period(cancelled: true),
          _period(id: 3),
        ]);
        expect((await preview()).map((item) => item.change), [
          WebUntisLessonChange.update,
        ]);
      });

      test('a held lesson outside the bell times cancels nothing', () async {
        await plan();
        service.timetable = timetable([
          _period(cancelled: true),
          _period(id: 2, start: 900, end: 945),
        ]);
        expect(await preview(), isEmpty);
      });

      test('a lesson WebUntis does not know is left alone', () async {
        await plan(start: 5, end: 5);
        final changes = {
          for (final item in await preview())
            item.lesson.periodStart: item.change,
        };
        expect(changes.containsKey(5), isFalse);
      });

      test('a reviewed lesson was held and keeps its review', () async {
        await plan();
        final item = (await preview()).single;
        await reviews.save(
          groupId: groupId,
          date: _monday,
          periodStart: 1,
          rating: LessonRating.good,
          progress: LessonProgress.done,
        );
        expect(await preview(), isEmpty);
        // Written between the preview and the sync.
        final result = await sync.importLessons([item]);
        expect(result.cancelled, 0);
        expect((await reviews.watchAll().first).single.rating, 'good');
      });

      test('unplanned slots are marked at the slot, others ignored', () async {
        await slots.replaceSlots(
          groupId: groupId,
          drafts: const [
            LessonSlotDraft(
              weekday: DateTime.monday,
              periodStart: 1,
              periodEnd: 1,
              categoryId: 'sonstige-mitarbeit',
            ),
            LessonSlotDraft(
              weekday: DateTime.monday,
              periodStart: 2,
              periodEnd: 2,
              categoryId: 'sonstige-mitarbeit',
            ),
          ],
        );
        service.timetable = timetable([
          _period(end: 575, cancelled: true),
          _period(id: 4, start: 700, end: 745, cancelled: true),
        ]);
        expect((await preview()).map((item) => item.lesson.periodStart), [
          1,
          2,
        ]);
        await sync.markUnplannedCancellations(
          groupId: groupId,
          start: _monday,
          end: _monday,
        );
        expect(await marked(), {(groupId, _monday, 1), (groupId, _monday, 2)});
        expect(await sessions.sessionsForGroup(groupId), isEmpty);
      });

      test('planning marks no lesson that is already in Classi', () async {
        await plan();
        await sync.markUnplannedCancellations(
          groupId: groupId,
          start: _monday,
          end: _monday,
        );
        expect(await marked(), isEmpty);
      });

      test('a lesson that takes place after all loses its mark', () async {
        await plan();
        await reviews.markCancelled(
          groupId: groupId,
          date: _monday,
          periodStart: 1,
        );
        service.timetable = timetable([
          _period(),
          _period(id: 2, start: 530, end: 575),
        ]);
        service.registers = {1: _register(1, topic: 'Addition')};
        final item = (await preview()).single;
        expect(item.change, WebUntisLessonChange.reinstate);
        final result = await sync.importLessons([item]);
        expect(result, (added: 0, updated: 1, cancelled: 0, skipped: 0));
        expect(await marked(), isEmpty);
        expect(
          (await sessions.sessionsForGroup(groupId)).single.label,
          'Addition',
        );
      });

      test('a single lesson is looked up only when connected', () async {
        Future<bool> lookUp(int period) => sync.isCancelled(
          groupId: groupId,
          date: _monday,
          periodStart: period,
          periodEnd: period,
        );
        expect(await lookUp(1), isTrue);
        expect(await lookUp(5), isFalse);
        service.connected = false;
        final loads = service.loads;
        expect(await lookUp(1), isFalse);
        expect(service.loads, loads);
      });
    });
  });
}
