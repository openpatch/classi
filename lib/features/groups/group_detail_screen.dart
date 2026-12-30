import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:drift/drift.dart' show Value;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use, table_calendar has not moved to material_ui
import 'package:flutter/material.dart' as legacy show Material, MaterialType;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../attachments/attachment_providers.dart';
import '../attachments/data/attachment_repository.dart';
import '../attachments/ui/attachment_list.dart';
import '../exams/ui/exams_card.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../shared/utils/grade_categories.dart';
import '../../shared/utils/file_dialogs.dart';
import '../../shared/utils/formatting.dart';
import '../../shared/widgets/adaptive_layout.dart';
import '../../shared/widgets/app_bar_title.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/content_constraints.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/student_link_chip.dart';
import '../../shared/widgets/surface_list_tile.dart';
import '../../shared/widgets/student_avatar.dart';
import '../../shared/widgets/swipe_action_background.dart';
import '../../shared/theme/app_ui.dart';
import '../attendance/attendance_state.dart';
import '../attendance/group_attendance_card.dart';
import '../groups/group_export_service.dart';
import '../../shared/utils/ods_writer.dart';
import 'timeframe_editor_sheet.dart';
import 'timeframe_grades_screen.dart';
import '../lists/list_repository.dart';
import '../lists/list_editor.dart';
import '../lessons/lesson_support.dart';
import '../lessons/lesson_widgets.dart';
import '../notes/note_editor.dart';
import '../notes/note_links.dart';
import '../schedule/lesson_cancellation.dart';
import '../schedule/lesson_planning.dart';
import '../schedule/lesson_schedule.dart';
import '../schedule/lesson_schedule_editor_sheet.dart';
import '../schedule/lesson_schedule_providers.dart';
import '../seating_plan/seating_fit.dart';
import '../seating_plan/seating_plan_fullscreen.dart';
import '../seating_plan/seating_plan_grid.dart';
import '../seating_plan/seating_plan_pdf.dart';
import '../seating_plan/seating_plan_selector_sheet.dart';
import '../seating_plan/seating_rules_sheet.dart';
import '../seating_plan/seating_suggestion.dart';
import '../students/student_batch_create_sheet.dart';
import '../students/student_form.dart';
import '../lessons/lesson_periods.dart';
import '../sessions/session_form.dart';
import '../sessions/session_repository.dart';
import '../students/student_import_parser.dart';
import '../students/student_repository.dart';
import '../students/student_sorting.dart';
import '../webuntis/webuntis_badge.dart';
import '../webuntis/webuntis_link.dart';
import '../webuntis/webuntis_link_picker.dart';
import '../webuntis/webuntis_lesson_sync_sheet.dart';
import '../webuntis/webuntis_student_import_sheet.dart';
import 'group_form.dart';
import 'group_picker_sheet.dart';

final groupProvider = StreamProvider.autoDispose.family<Group?, int>(
  (ref, groupId) => ref.watch(groupRepositoryProvider).watchGroup(groupId),
);

final groupStudentsProvider = StreamProvider.autoDispose
    .family<List<Student>, int>(
      (ref, groupId) => ref
          .watch(studentRepositoryProvider)
          .watchByGroup(
            groupId,
            sortField: ref.watch(studentSortFieldProvider),
          ),
    );

final groupAveragesProvider = StreamProvider.autoDispose
    .family<Map<int, double>, int>(
      (ref, groupId) =>
          ref.watch(gradeRepositoryProvider).watchGroupAverages(groupId),
    );

final groupCategoryAveragesProvider = StreamProvider.autoDispose
    .family<Map<int, Map<String, double>>, int>(
      (ref, groupId) => ref
          .watch(gradeRepositoryProvider)
          .watchGroupCategoryAverages(groupId),
    );

final groupNotesProvider = StreamProvider.autoDispose
    .family<List<TeacherNote>, int>(
      (ref, groupId) =>
          ref.watch(noteRepositoryProvider).watchNotesForGroup(groupId),
    );

final archivedGroupNotesProvider = StreamProvider.autoDispose
    .family<List<TeacherNote>, int>(
      (ref, groupId) =>
          ref.watch(noteRepositoryProvider).watchArchivedNotesForGroup(groupId),
    );

final groupListsProvider = StreamProvider.autoDispose
    .family<List<Checklist>, int>(
      (ref, groupId) => ref.watch(listRepositoryProvider).watchLists(groupId),
    );

final archivedGroupListsProvider = StreamProvider.autoDispose
    .family<List<Checklist>, int>(
      (ref, groupId) =>
          ref.watch(listRepositoryProvider).watchArchivedLists(groupId),
    );

final groupListProgressProvider = StreamProvider.autoDispose
    .family<Map<int, ListProgress>, int>(
      (ref, groupId) =>
          ref.watch(listRepositoryProvider).watchListProgress(groupId: groupId),
    );

final groupSessionSummariesProvider = StreamProvider.autoDispose
    .family<List<SessionSummary>, int>(
      (ref, groupId) => ref
          .watch(sessionRepositoryProvider)
          .watchGroupSessionSummaries(groupId),
    );

// Providers for timeframe-specific student data
final studentGradesInTimeframeProvider = StreamProvider.autoDispose
    .family<List<GradeEntry>, (int, DateTime, DateTime)>(
      (ref, params) => ref
          .watch(gradeRepositoryProvider)
          .watchGradesForStudentInDateRange(params.$1, params.$2, params.$3),
    );

final studentAttendanceInTimeframeProvider = StreamProvider.autoDispose
    .family<List<AttendanceLog>, (int, DateTime, DateTime)>(
      (ref, params) => ref
          .watch(attendanceRepositoryProvider)
          .watchAttendanceForStudentInDateRange(
            params.$1,
            params.$2,
            params.$3,
          ),
    );

final studentMaterialInTimeframeProvider = StreamProvider.autoDispose
    .family<List<MaterialLog>, (int, DateTime, DateTime)>(
      (ref, params) => ref
          .watch(materialRepositoryProvider)
          .watchMaterialForStudentInDateRange(params.$1, params.$2, params.$3),
    );

final studentHomeworkInTimeframeProvider = StreamProvider.autoDispose
    .family<List<HomeworkLog>, (int, DateTime, DateTime)>(
      (ref, params) => ref
          .watch(homeworkRepositoryProvider)
          .watchHomeworkForStudentInDateRange(params.$1, params.$2, params.$3),
    );

String _lessonModeLocation({
  required int groupId,
  required DateTime date,
  String? categoryId,
  LessonPeriods? periods,
}) {
  final normalizedCategoryId = categoryId?.trim();
  return Uri(
    path: '/groups/$groupId/lesson',
    queryParameters: {
      'date': encodeLessonDate(date),
      if (normalizedCategoryId != null && normalizedCategoryId.isNotEmpty)
        'category': normalizedCategoryId,
      if (periods != null) 'periods': encodeLessonPeriods(periods),
    },
  ).toString();
}

class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({required this.groupId, super.key});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortField = ref.watch(studentSortFieldProvider);
    final groupValue = ref.watch(groupProvider(groupId));
    final studentsValue = ref.watch(groupStudentsProvider(groupId));
    final averagesValue = ref.watch(groupAveragesProvider(groupId));
    final categoryAveragesValue = ref.watch(
      groupCategoryAveragesProvider(groupId),
    );
    final notesValue = ref.watch(groupNotesProvider(groupId));
    final archivedNotesValue = ref.watch(archivedGroupNotesProvider(groupId));
    final listsValue = ref.watch(groupListsProvider(groupId));
    final archivedListsValue = ref.watch(archivedGroupListsProvider(groupId));
    final listProgressValue = ref.watch(groupListProgressProvider(groupId));
    final sessionSummariesValue = ref.watch(
      groupSessionSummariesProvider(groupId),
    );
    final webUntisConnected =
        ref.watch(webUntisConnectionProvider).value != null;

    return groupValue.when(
      data: (group) {
        if (group == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.groups_outlined,
              title: 'Missing group',
            ),
          );
        }

        final archived = group.archivedAt != null;
        final groupColor = colorFromHex(group.colorHex);
        final appBarForeground = onColorForBackground(groupColor);
        final gradeScaleEntries = parseGradeScaleEntries(group.gradeScaleJson);
        final categories = parseGradeCategories(group.gradeCategoriesJson);
        final archivedDate = group.archivedAt == null
            ? null
            : DateFormat.yMMMd(context.locale.toLanguageTag())
                  .format(group.archivedAt!);
        final students = studentsValue.value ?? const <Student>[];

        return Scaffold(
          appBar: AppBar(
            backgroundColor: groupColor,
            foregroundColor: appBarForeground,
            title: AppBarTitle(title: group.name, subtitle: 'groups'.tr()),
            actions: [
              IconButton(
                onPressed: () => _exportGroup(context, ref, group.name),
                icon: const Icon(Icons.download_outlined),
                tooltip: 'export'.tr(),
              ),
              IconButton(
                onPressed: () => _editGroup(context, ref, group),
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'edit'.tr(),
              ),
            ],
          ),
          floatingActionButton: archived
              ? null
              : LessonCategoryFabMenu(
                  categories: categories,
                  heroTagPrefix: 'group-lesson-$groupId',
                  mainLabel: 'open_lesson_mode'.tr(),
                  mainIcon: Icons.menu_book_outlined,
                  onSelected: (category) => context.push(
                    _lessonModeLocation(
                      groupId: groupId,
                      date: DateTime.now(),
                      categoryId: category.id,
                    ),
                  ),
                ),
          body: ContentConstraints(
            maxWidth: kWideContentMaxWidth,
            child: SingleChildScrollView(
              padding: screenPadding(context, hasFab: !archived),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (archived && archivedDate != null) ...[
                    Card(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: ListTile(
                        leading: const Icon(Icons.archive_outlined),
                        title: Text(
                          'archived_banner'.tr(
                            namedArgs: {'date': archivedDate},
                          ),
                        ),
                        onTap: () => ref
                            .read(groupRepositoryProvider)
                            .unarchiveGroup(group.id),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.large),
                  ],
                  AdaptivePanes(
                    panes: [
                      AdaptivePane(
                        id: 'overview',
                        side: true,
                        child: Card(
                          child: Padding(
                            padding: appCardPadding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: AppSpacing.small,
                                  runSpacing: AppSpacing.small,
                                  children: [
                                    Chip(
                                      avatar: const Icon(
                                        Icons.people_outline,
                                        size: 18,
                                      ),
                                      label: Text(
                                        '${students.length} ${'students'.tr()}',
                                      ),
                                    ),
                                    Chip(
                                      avatar: const Icon(
                                        Icons.category_outlined,
                                        size: 18,
                                      ),
                                      label: Text(
                                        '${categories.length} ${'grade_categories'.tr()}',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.small),
                                ExpansionTile(
                                  tilePadding: EdgeInsets.zero,
                                  title: Text('grades'.tr()),
                                  childrenPadding: const EdgeInsets.only(
                                    bottom: AppSpacing.small,
                                  ),
                                  children: [
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Wrap(
                                        spacing: AppSpacing.small,
                                        runSpacing: AppSpacing.small,
                                        children: [
                                          for (final grade in parseGradeScale(
                                            group.gradeScaleJson,
                                          ))
                                            Chip(label: Text(grade)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.medium),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Wrap(
                                        spacing: AppSpacing.small,
                                        runSpacing: AppSpacing.small,
                                        children: [
                                          for (final category in categories)
                                            Chip(
                                              avatar: CircleAvatar(
                                                radius: 8,
                                                backgroundColor:
                                                    colorForCategory(category),
                                              ),
                                              label: Text(
                                                '${categoryPathName(category, categories)} (${formatNumber(category.weight)})',
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      AdaptivePane(
                        id: 'exams',
                        priority: 1,
                        child: ExamsCard(group: group, archived: archived),
                      ),
                      AdaptivePane(
                        id: 'timeframes',
                        side: true,
                        child: _TimeframesCard(
                          groupId: group.id,
                          schoolYearId: group.schoolYearId,
                          archived: archived,
                          gradeScaleEntries: gradeScaleEntries,
                        ),
                      ),
                      AdaptivePane(
                        id: 'schedule',
                        side: true,
                        child: _LessonScheduleCard(
                          groupId: group.id,
                          schoolYearId: group.schoolYearId,
                          categories: categories,
                          archived: archived,
                          onSyncWebUntis: archived || !webUntisConnected
                              ? null
                              : () => _syncWebUntisLessons(context, ref, group),
                        ),
                      ),
                      AdaptivePane(
                        id: 'calendar',
                        side: true,
                        child: _LessonCalendarCard(
                          groupId: group.id,
                          groupColor: groupColor,
                          categories: categories,
                        ),
                      ),
                      AdaptivePane(
                        id: 'sessions',
                        child: _SessionsOverviewCard(
                          groupId: group.id,
                          categories: categories,
                          gradeScaleEntries: gradeScaleEntries,
                          sessionSummariesValue: sessionSummariesValue,
                          archived: archived,
                          onAddSession: archived
                              ? null
                              : () => _addSession(
                                  context,
                                  ref,
                                  group.id,
                                  categories,
                                ),
                          onSyncWebUntis: archived || !webUntisConnected
                              ? null
                              : () => _syncWebUntisLessons(context, ref, group),
                          onEditSession: archived
                              ? null
                              : (summary) =>
                                    _editSession(context, ref, summary.session),
                          onDeleteSession: archived
                              ? null
                              : (summary) => _deleteSession(
                                  context,
                                  ref,
                                  summary.session,
                                ),
                          onSetCancelled: archived
                              ? null
                              : (summary, cancelled) => setLessonCancelled(
                                  context: context,
                                  ref: ref,
                                  groupId: group.id,
                                  date: summary.session.date,
                                  periodStart: summary.session.periodStart,
                                  cancelled: cancelled,
                                ),
                          cancelled: ref.watch(
                            groupCancelledLessonsProvider(group.id),
                          ),
                        ),
                      ),
                      AdaptivePane(
                        id: 'attendance',
                        side: true,
                        child: GroupAttendanceCard(
                          groupId: group.id,
                          students: students,
                        ),
                      ),
                      AdaptivePane(
                        id: 'students',
                        priority: 2,
                        child: studentsValue.when(
                          data: (loadedStudents) => _StudentsSection(
                            students: loadedStudents,
                            sortField: sortField,
                            gradeScaleEntries: gradeScaleEntries,
                            categories: categories,
                            averagesValue: averagesValue,
                            categoryAveragesValue: categoryAveragesValue,
                            groupId: group.id,
                            groupName: group.name,
                            onAddStudent: archived
                                ? null
                                : () => _addStudent(context, ref, group.id),
                            onBatchCreateStudents: archived
                                ? null
                                : () => _batchCreateStudents(
                                    context,
                                    ref,
                                    group.id,
                                  ),
                            onImportStudents: archived
                                ? null
                                : () => _importWebUntisStudents(
                                    context,
                                    ref,
                                    group.id,
                                  ),
                            onCopyStudents: archived
                                ? null
                                : () => _copyStudentsFromGroup(
                                    context,
                                    ref,
                                    group.id,
                                  ),
                            onSyncWebUntisStudents:
                                archived || !webUntisConnected
                                ? null
                                : () => _syncWebUntisStudents(
                                    context,
                                    ref,
                                    group,
                                  ),
                            webUntisLink: WebUntisGroupLink.ofGroup(group),
                            onChangeWebUntisLink: archived || !webUntisConnected
                                ? null
                                : () => _relinkWebUntis(context, ref, group),
                          ),
                          error: (error, stackTrace) => AppErrorText(
                            error: error,
                            stackTrace: stackTrace,
                          ),
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                        ),
                      ),
                      AdaptivePane(
                        id: 'lists',
                        child: _GroupListsCard(
                          groupId: group.id,
                          activeListsValue: listsValue,
                          archivedListsValue: archivedListsValue,
                          progress:
                              listProgressValue.value ??
                              const <int, ListProgress>{},
                          onAddList: archived
                              ? null
                              : () => _createList(context, ref, group),
                          onEditList: (list) => _editList(context, ref, list),
                          onArchiveList: (list) => ref
                              .read(listRepositoryProvider)
                              .archiveList(list.id),
                          onUnarchiveList: (list) => ref
                              .read(listRepositoryProvider)
                              .unarchiveList(list.id),
                          onDeleteList: (list) =>
                              _deleteList(context, ref, list),
                          onDeleteListDirect: (list) => ref
                              .read(listRepositoryProvider)
                              .deleteList(list.id),
                        ),
                      ),
                      AdaptivePane(
                        id: 'notes',
                        child: _GroupNotesCard(
                          activeNotesValue: notesValue,
                          archivedNotesValue: archivedNotesValue,
                          students: students,
                          onEditNote: (note) =>
                              _editNote(context, ref, group, students, note),
                          onToggleNote: (note) => ref
                              .read(noteRepositoryProvider)
                              .toggleTodo(note, !note.todoDone),
                          onArchiveNote: (note) => ref
                              .read(noteRepositoryProvider)
                              .archiveNote(note.id),
                          onUnarchiveNote: (note) => ref
                              .read(noteRepositoryProvider)
                              .unarchiveNote(note.id),
                          onDeleteNote: (note) =>
                              _deleteNote(context, ref, note),
                          onDeleteNoteDirect: (note) => ref
                              .read(noteRepositoryProvider)
                              .deleteNote(note.id),
                          onAddNote: archived
                              ? null
                              : () => _addGroupNote(
                                  context,
                                  ref,
                                  group,
                                  students,
                                ),
                        ),
                      ),
                      AdaptivePane(
                        id: 'attachments',
                        side: true,
                        child: AttachmentsCard(
                          scope: GroupAttachments(group.id),
                          readOnly: archived,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
      error: (error, stackTrace) =>
          AppErrorScaffold(error: error, stackTrace: stackTrace),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }

  Future<void> _addStudent(
    BuildContext context,
    WidgetRef ref,
    int groupId,
  ) async {
    final result = await showStudentFormSheet(context: context);
    if (result == null) {
      return;
    }

    try {
      await ref
          .read(studentRepositoryProvider)
          .addStudent(
            groupId: groupId,
            firstName: result.firstName,
            lastName: result.lastName,
            callName: result.callName,
            originNote: result.originNote,
            avatarJson: result.avatarJson,
          );
      _refreshStudentSection(ref, groupId);
    } catch (e, st) {
      developer.log(
        'Failed to add student',
        name: 'classi.group_detail',
        level: 1000,
        error: e,
        stackTrace: st,
      );
      if (context.mounted) {
        showErrorSnackBar(
          context,
          'generic_error'.tr(),
          error: e,
          stackTrace: st,
        );
      }
    }
  }

  Future<void> _batchCreateStudents(
    BuildContext context,
    WidgetRef ref,
    int groupId,
  ) async {
    final drafts = await showStudentBatchCreateSheet(context: context);
    if (drafts == null || drafts.isEmpty) {
      return;
    }

    try {
      await ref
          .read(studentRepositoryProvider)
          .addStudents(groupId: groupId, students: drafts);
      _refreshStudentSection(ref, groupId);
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'students_created'.tr(
              namedArgs: {'count': drafts.length.toString()},
            ),
          ),
        ),
      );
    } catch (e, st) {
      developer.log(
        'Failed to batch create students',
        name: 'classi.group_detail',
        level: 1000,
        error: e,
        stackTrace: st,
      );
      if (context.mounted) showErrorSnackBar(context, 'generic_error'.tr());
    }
  }

  Future<void> _importWebUntisStudents(
    BuildContext context,
    WidgetRef ref,
    int groupId,
  ) async {
    final session = ref.read(appSessionProvider);
    session.suspendBackgroundLock();
    PlatformFile? file;
    try {
      file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['csv', 'tsv', 'txt'],
      );
    } finally {
      session.resumeBackgroundLock();
    }
    if (file == null) {
      return;
    }

    try {
      final bytes = await file.readAsBytes();
      final drafts = parseWebUntisStudentText(
        utf8.decode(bytes, allowMalformed: true),
      );
      await ref
          .read(studentRepositoryProvider)
          .addStudents(groupId: groupId, students: drafts);
      _refreshStudentSection(ref, groupId);
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'students_imported'.tr(
              namedArgs: {'count': drafts.length.toString()},
            ),
          ),
        ),
      );
    } on FormatException catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message.tr())));
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('webuntis_import_failed'.tr())));
    }
  }

  /// Resolves what a group stands for in WebUntis, asking once and
  /// remembering the answer on the group.
  Future<WebUntisGroupLink?> _resolveLink(
    BuildContext context,
    WidgetRef ref,
    Group group,
  ) async {
    return WebUntisGroupLink.ofGroup(group) ??
        await _changeWebUntisLink(context, ref, group);
  }

  /// Lets the teacher link [group] to a WebUntis course or class, or remove
  /// the link. Returns the chosen link, `null` when the teacher removed it or
  /// backed out.
  Future<WebUntisGroupLink?> _changeWebUntisLink(
    BuildContext context,
    WidgetRef ref,
    Group group,
  ) async {
    final choice = await showWebUntisLinkPicker(
      context: context,
      linked: WebUntisGroupLink.ofGroup(group) != null,
    );
    final repository = ref.read(groupRepositoryProvider);
    switch (choice) {
      case null:
        return null;
      case WebUntisUnlink():
        await repository.setWebUntisKlasseId(groupId: group.id, klasseId: null);
        return null;
      case WebUntisLinkTo(:final link):
        if (link.isCourse) {
          await repository.setWebUntisLessonIds(
            groupId: group.id,
            lessonIds: encodeLessonIds(link.lessonIds),
          );
        } else {
          await repository.setWebUntisKlasseId(
            groupId: group.id,
            klasseId: link.klasseId,
          );
        }
        return link;
    }
  }

  /// Changes the group's link and, when it now points somewhere, goes straight
  /// on to its students: the link alone lives on the group, and only the
  /// student import gives each student the WebUntis id attendance needs.
  Future<void> _relinkWebUntis(
    BuildContext context,
    WidgetRef ref,
    Group group,
  ) async {
    final link = await _changeWebUntisLink(context, ref, group);
    if (link == null || !context.mounted) {
      return;
    }
    await _importWebUntisRoster(context, ref, group.id, link);
  }

  Future<void> _syncWebUntisStudents(
    BuildContext context,
    WidgetRef ref,
    Group group,
  ) async {
    final link = await _resolveLink(context, ref, group);
    if (link == null || !context.mounted) {
      return;
    }
    await _importWebUntisRoster(context, ref, group.id, link);
  }

  Future<void> _syncWebUntisLessons(
    BuildContext context,
    WidgetRef ref,
    Group group,
  ) async {
    final link = await _resolveLink(context, ref, group);
    if (link == null || !context.mounted) return;
    await showWebUntisLessonSyncSheet(
      context: context,
      groupId: group.id,
      schoolYearId: group.schoolYearId,
    );
  }

  Future<void> _importWebUntisRoster(
    BuildContext context,
    WidgetRef ref,
    int groupId,
    WebUntisGroupLink link,
  ) async {
    final result = await showWebUntisStudentImportSheet(
      context: context,
      groupId: groupId,
      link: link,
    );
    if (result == null || !context.mounted) {
      return;
    }

    _refreshStudentSection(ref, groupId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'webuntis_students_imported'.tr(
            namedArgs: {
              'added': result.added.toString(),
              'linked': result.linked.toString(),
              'skipped': result.skipped.toString(),
            },
          ),
        ),
      ),
    );
  }

  void _refreshStudentSection(WidgetRef ref, int groupId) {
    ref.invalidate(groupStudentsProvider(groupId));
    ref.invalidate(groupAveragesProvider(groupId));
    ref.invalidate(groupCategoryAveragesProvider(groupId));
  }

  Future<void> _createList(
    BuildContext context,
    WidgetRef ref,
    Group group,
  ) async {
    final result = await showListEditorDialog(
      context: context,
      groups: [group],
      initialGroupId: group.id,
      allowGroupSelection: false,
      fixedGroupName: group.name,
      title: 'new_list'.tr(),
      actionLabel: 'add'.tr(),
    );
    if (result == null) {
      return;
    }

    try {
      await ref
          .read(listRepositoryProvider)
          .createListWithOptions(
            groupId: group.id,
            name: result.name,
            populateFromGroupStudents: result.populateFromGroupStudents,
            sortField: ref.read(studentSortFieldProvider),
          );
    } catch (e, st) {
      developer.log(
        'Failed to create list',
        name: 'classi.group_detail',
        level: 1000,
        error: e,
        stackTrace: st,
      );
      if (context.mounted) showErrorSnackBar(context, 'generic_error'.tr());
    }
  }

  Future<void> _addGroupNote(
    BuildContext context,
    WidgetRef ref,
    Group group,
    List<Student> students,
  ) async {
    final result = await showNoteEditorSheet(
      context: context,
      groups: [group],
      students: students,
      initialGroupId: group.id,
      title: 'add_group_note'.tr(),
    );
    if (result == null) {
      return;
    }

    try {
      await ref
          .read(noteRepositoryProvider)
          .saveNote(
            body: result.body,
            groupId: result.groupId,
            studentIds: result.studentIds,
            isTodo: result.isTodo,
            createdAt: result.createdAt,
          );
    } catch (e, st) {
      developer.log(
        'Failed to add note',
        name: 'classi.group_detail',
        level: 1000,
        error: e,
        stackTrace: st,
      );
      if (context.mounted) showErrorSnackBar(context, 'generic_error'.tr());
    }
  }

  Future<void> _editList(
    BuildContext context,
    WidgetRef ref,
    Checklist list,
  ) async {
    final name = await _showListNameDialog(
      context: context,
      initialName: list.name,
      title: 'edit'.tr(),
      actionLabel: 'save'.tr(),
    );
    if (name == null || name.isEmpty) {
      return;
    }

    try {
      await ref
          .read(listRepositoryProvider)
          .renameList(listId: list.id, name: name);
    } catch (e, st) {
      developer.log(
        'Failed to rename list',
        name: 'classi.group_detail',
        level: 1000,
        error: e,
        stackTrace: st,
      );
      if (context.mounted) showErrorSnackBar(context, 'generic_error'.tr());
    }
  }

  Future<String?> _showListNameDialog({
    required BuildContext context,
    required String title,
    required String actionLabel,
    String? initialName,
  }) async {
    final controller = TextEditingController(text: initialName);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: 'new_list'.tr()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
    controller.dispose();
    return name;
  }

  Future<void> _deleteList(
    BuildContext context,
    WidgetRef ref,
    Checklist list,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'confirm_delete'.tr(namedArgs: {'name': list.name}),
      body: list.name,
    );
    if (confirmed) {
      try {
        await ref.read(listRepositoryProvider).deleteList(list.id);
      } catch (e, st) {
        developer.log(
          'Failed to delete list',
          name: 'classi.group_detail',
          level: 1000,
          error: e,
          stackTrace: st,
        );
        if (context.mounted) showErrorSnackBar(context, 'generic_error'.tr());
      }
    }
  }

  Future<void> _editNote(
    BuildContext context,
    WidgetRef ref,
    Group group,
    List<Student> students,
    TeacherNote note,
  ) async {
    final result = await showNoteEditorSheet(
      context: context,
      groups: [group],
      students: students,
      initialGroupId: note.groupId,
      initialStudentIds: noteStudentIds(note),
      initialBody: note.body,
      initialIsTodo: note.isTodo,
      initialCreatedAt: note.createdAt,
      title: 'edit_note'.tr(),
    );
    if (result == null) {
      return;
    }

    try {
      await ref
          .read(noteRepositoryProvider)
          .updateNote(
            note: note,
            body: result.body,
            groupId: result.groupId,
            studentIds: result.studentIds,
            isTodo: result.isTodo,
            createdAt: result.createdAt,
          );
    } catch (e, st) {
      developer.log(
        'Failed to update note',
        name: 'classi.group_detail',
        level: 1000,
        error: e,
        stackTrace: st,
      );
      if (context.mounted) showErrorSnackBar(context, 'generic_error'.tr());
    }
  }

  Future<void> _deleteNote(
    BuildContext context,
    WidgetRef ref,
    TeacherNote note,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'confirm_delete'.tr(namedArgs: {'name': 'note_body'.tr()}),
      body: note.body,
    );
    if (confirmed) {
      try {
        await ref.read(noteRepositoryProvider).deleteNote(note.id);
      } catch (e, st) {
        developer.log(
          'Failed to delete note',
          name: 'classi.group_detail',
          level: 1000,
          error: e,
          stackTrace: st,
        );
        if (context.mounted) showErrorSnackBar(context, 'generic_error'.tr());
      }
    }
  }

  /// Takes another group's students over into this one.
  ///
  /// The same class taught in a second subject is a second group, and typing
  /// the roster in twice is the price of that today. Students already here are
  /// recognised by name and only filled in, so this can be run again whenever
  /// the other group has learned something new about them.
  Future<void> _copyStudentsFromGroup(
    BuildContext context,
    WidgetRef ref,
    int groupId,
  ) async {
    final source = await showGroupPickerSheet(
      context: context,
      excludeGroupId: groupId,
      title: 'copy_students_from_group'.tr(),
    );
    if (source == null || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      final studentRepository = ref.read(studentRepositoryProvider);
      final result = await studentRepository.copyStudentsFromGroup(
        sourceGroupId: source.id,
        targetGroupId: groupId,
      );
      // The rules are about the same two people whichever subject they sit in,
      // so they come along with the students they name.
      final rules = await ref
          .read(studentRelationRepositoryProvider)
          .copyRelationsBetweenGroups(
            sourceGroupId: source.id,
            targetGroupId: groupId,
          );

      var removed = 0;
      if (result.notInSource.isNotEmpty && context.mounted) {
        removed = await _removeStudentsMissingFrom(
          context,
          studentRepository,
          students: result.notInSource,
          sourceName: source.name,
        );
        if (removed > 0) await ref.read(documentGarbageCollectorProvider)();
      }

      final parts = [
        'copy_students_result'.tr(
          namedArgs: {
            'added': result.added.toString(),
            'updated': result.updated.toString(),
          },
        ),
        if (rules > 0)
          'copy_seating_rules_result'.tr(
            namedArgs: {'count': rules.toString()},
          ),
        if (removed > 0)
          'removed_students_result'.tr(
            namedArgs: {'count': removed.toString()},
          ),
      ];
      messenger.showSnackBar(SnackBar(content: Text(parts.join(' · '))));
    } on Object catch (error, stackTrace) {
      if (context.mounted) {
        showErrorSnackBar(
          context,
          'generic_error'.tr(),
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  /// Offers to take out the students the other group no longer has.
  ///
  /// Always an explicit ask: a student leaving a group takes their grades,
  /// attendance and notes with them, and a copy action is no place to do that
  /// on its own. Returns how many were removed.
  Future<int> _removeStudentsMissingFrom(
    BuildContext context,
    StudentRepository studentRepository, {
    required List<Student> students,
    required String sourceName,
  }) async {
    const shown = 8;
    final names = students
        .map((student) => '${student.firstName} ${student.lastName}')
        .toList();
    final listed = names.length > shown
        ? '${names.take(shown).join(', ')} …'
        : names.join(', ');

    final confirmed = await showConfirmDialog(
      context: context,
      title: 'remove_missing_students'.tr(
        namedArgs: {'count': students.length.toString()},
      ),
      body: 'remove_missing_students_body'.tr(
        namedArgs: {'names': listed, 'group': sourceName},
      ),
      confirmKey: 'delete',
    );
    if (!confirmed) return 0;

    for (final student in students) {
      await studentRepository.deleteStudent(student.id);
    }
    return students.length;
  }

  /// Exports the group as one spreadsheet: grades, attendance, homework,
  /// material and a summary, a sheet each.
  Future<void> _exportGroup(
    BuildContext context,
    WidgetRef ref,
    String groupName,
  ) async {
    final service = ref.read(groupExportServiceProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await service.exportGroupOds(
        groupId: groupId,
        groupName: groupName,
      );
      if (!context.mounted) return;
      final session = ref.read(appSessionProvider);
      final saved = await shareOrSaveFile(
        file: result.file,
        filename: result.filename,
        mimeType: odsMimeType,
        subject: result.filename,
        saveWithDialog: (bytes) async {
          session.suspendBackgroundLock();
          try {
            return await saveBytesWithDialog(
              fileName: result.filename,
              bytes: bytes,
              extensions: const ['ods'],
              mimeType: odsMimeType,
            );
          } finally {
            session.resumeBackgroundLock();
          }
        },
      );
      if (saved && context.mounted) {
        messenger.showSnackBar(SnackBar(content: Text('export_success'.tr())));
      }
    } catch (e, st) {
      developer.log(
        'Export failed',
        name: 'classi.group_detail',
        error: e,
        stackTrace: st,
      );
      if (context.mounted) {
        messenger.showSnackBar(SnackBar(content: Text('export_failed'.tr())));
      }
    }
  }

  Future<void> _editGroup(
    BuildContext context,
    WidgetRef ref,
    Group group,
  ) async {
    final gradeSystems = ref.read(gradeSystemControllerProvider).systems;
    if (gradeSystems.isEmpty) {
      return;
    }

    final schoolYears = await ref
        .read(schoolYearRepositoryProvider)
        .allSchoolYears();
    if (!context.mounted) {
      return;
    }

    final result = await showGroupFormSheet(
      context: context,
      gradeSystems: gradeSystems,
      schoolYears: schoolYears,
      initialSchoolYearId: group.schoolYearId,
      initialName: group.name,
      initialGroupColorHex: group.colorHex,
      initialGradeScale: parseGradeScaleEntries(group.gradeScaleJson),
      initialGradeCategories: parseGradeCategories(group.gradeCategoriesJson),
      title: 'edit'.tr(),
    );
    if (result == null) {
      return;
    }

    try {
      await ref
          .read(groupRepositoryProvider)
          .updateGroup(
            id: group.id,
            name: result.name,
            colorHex: result.colorHex,
            gradeScale: result.gradeScale,
            gradeCategories: result.gradeCategories,
            schoolYearId: Value(result.schoolYearId),
          );
    } catch (e, st) {
      developer.log(
        'Failed to edit group',
        name: 'classi.group_detail',
        level: 1000,
        error: e,
        stackTrace: st,
      );
      if (context.mounted) showErrorSnackBar(context, 'generic_error'.tr());
    }
  }

  /// Plans a lesson, pre-filled from the group's weekly schedule (or the
  /// pattern inferred from its past lessons) so the common case is one tap.
  Future<void> _addSession(
    BuildContext context,
    WidgetRef ref,
    int groupId,
    List<GradeCategory> categories,
  ) {
    return planNextLesson(
      context: context,
      ref: ref,
      groupId: groupId,
      categories: categories,
    );
  }

  Future<void> _editSession(
    BuildContext context,
    WidgetRef ref,
    Session session,
  ) async {
    final result = await showSessionFormSheet(
      context: context,
      gradeCategories: const [],
      initialDate: session.date,
      initialLabel: session.label,
      initialDescription: session.description,
      initialCategoryId: session.categoryId,
      initialPeriodStart: session.periodStart,
      initialPeriodEnd: session.periodEnd,
      title: 'edit_session'.tr(),
    );
    if (result == null) return;

    try {
      await ref
          .read(sessionRepositoryProvider)
          .updateSession(
            id: session.id,
            label: result.label,
            description: result.description,
            periodStart: result.periodStart,
            periodEnd: result.periodEnd,
          );
    } catch (e, st) {
      developer.log(
        'Failed to edit session',
        name: 'classi.group_detail',
        level: 1000,
        error: e,
        stackTrace: st,
      );
      if (context.mounted) showErrorSnackBar(context, 'generic_error'.tr());
    }
  }

  Future<void> _deleteSession(
    BuildContext context,
    WidgetRef ref,
    Session session,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'confirm_delete'.tr(
        namedArgs: {
          'name': session.label.isEmpty ? session.categoryName : session.label,
        },
      ),
      body: 'confirm_delete_session_body'.tr(),
    );
    if (!confirmed) return;

    try {
      await ref.read(sessionRepositoryProvider).deleteSession(session.id);
    } catch (e, st) {
      developer.log(
        'Failed to delete session',
        name: 'classi.group_detail',
        level: 1000,
        error: e,
        stackTrace: st,
      );
      if (context.mounted) showErrorSnackBar(context, 'generic_error'.tr());
    }
  }
}

class _TimeframesCard extends ConsumerWidget {
  const _TimeframesCard({
    required this.groupId,
    required this.schoolYearId,
    required this.archived,
    required this.gradeScaleEntries,
  });

  final int groupId;
  final int? schoolYearId;
  final bool archived;
  final List<GradeScaleEntry> gradeScaleEntries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeframesValue = ref.watch(groupTimeframesProvider(groupId));
    final schoolYearId = this.schoolYearId;
    final schoolYear = schoolYearId == null
        ? null
        : ref.watch(schoolYearProvider(schoolYearId)).asData?.value;

    return Card(
      child: Padding(
        padding: appCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'timeframes'.tr(),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (schoolYear != null)
                        Text(
                          'school_year_name'.tr(
                            namedArgs: {'year': schoolYear.label},
                          ),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                    ],
                  ),
                ),
                if (!archived && schoolYear != null)
                  FilledButton.tonal(
                    onPressed: () => _addTimeframe(context, ref, schoolYear),
                    child: Text('add_timeframe'.tr()),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            if (schoolYearId == null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.large,
                  ),
                  child: Text(
                    'group_without_school_year'.tr(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              timeframesValue.when(
                data: (timeframes) => timeframes.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.large,
                          ),
                          child: Text(
                            'no_timeframes'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ),
                      )
                    : _TimeframesTable(
                        groupId: groupId,
                        timeframes: timeframes,
                        allTimeframes: timeframes,
                        gradeScaleEntries: gradeScaleEntries,
                        archived: archived,
                      ),
                error: (error, stackTrace) =>
                    AppErrorText(error: error, stackTrace: stackTrace),
                loading: () => const Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _addTimeframe(
    BuildContext context,
    WidgetRef ref,
    SchoolYear schoolYear,
  ) async {
    final result = await showTimeframeEditorSheet(
      context: context,
      schoolYear: schoolYear,
      timeframeRepository: ref.read(timeframeRepositoryProvider),
    );
    if (result != null) {
      await ref
          .read(timeframeRepositoryProvider)
          .saveTimeframe(
            schoolYearId: schoolYear.id,
            label: result.label,
            startDate: result.startDate,
            endDate: result.endDate,
          );
    }
  }
}

class _TimeframesTable extends ConsumerWidget {
  const _TimeframesTable({
    required this.groupId,
    required this.timeframes,
    required this.allTimeframes,
    required this.gradeScaleEntries,
    required this.archived,
  });

  final int groupId;
  final List<Timeframe> timeframes;
  final List<Timeframe> allTimeframes;
  final List<GradeScaleEntry> gradeScaleEntries;
  final bool archived;

  String _formatPercent(int count, int total) {
    if (total == 0) return '–';
    return '${(count / total * 100).round()}%';
  }

  String _avgFinalGrade(List<TimeframeGrade> grades) {
    if (grades.isEmpty) return '–';
    final values = grades
        .map((g) => gradeValueToNumber(g.grade, gradeScaleEntries))
        .whereType<double>()
        .toList();
    if (values.isEmpty) return grades.first.grade;
    final avg = values.reduce((a, b) => a + b) / values.length;
    return gradeLabelForNumericValue(avg, gradeScaleEntries);
  }

  List<Timeframe> _findOverlaps(Timeframe target, List<Timeframe> all) {
    return [
      for (final t in all)
        if (t.id != target.id &&
            t.startDate.isBefore(target.endDate.add(const Duration(days: 1))) &&
            t.endDate.isAfter(
              target.startDate.subtract(const Duration(days: 1)),
            ))
          t,
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const _TimeframesTableHeader(),
        const Divider(height: 1),
        for (var i = 0; i < timeframes.length; i++) ...[
          _buildRow(context, ref, timeframes[i]),
          if (i < timeframes.length - 1) const Divider(height: 1),
        ],
      ],
    );
  }

  Widget _buildRow(BuildContext context, WidgetRef ref, Timeframe timeframe) {
    final params = (
      groupId: groupId,
      startDate: timeframe.startDate,
      endDate: timeframe.endDate,
    );
    final gradesValue = ref.watch(timeframeGradesProvider(timeframe.id));
    final attendanceValue = ref.watch(timeframeAttendanceProvider(params));
    final materialValue = ref.watch(timeframeMaterialProvider(params));
    final homeworkValue = ref.watch(timeframeHomeworkProvider(params));

    final grades = gradesValue.asData?.value ?? [];
    final attendanceLogs = attendanceValue.asData?.value ?? {};
    final materialLogs = materialValue.asData?.value ?? {};
    final homeworkLogs = homeworkValue.asData?.value ?? {};

    final allAttendance = attendanceLogs.values.expand((l) => l).toList();
    final allMaterial = materialLogs.values.expand((l) => l).toList();
    final allHomework = homeworkLogs.values.expand((l) => l).toList();

    final presentCount = allAttendance.where((l) => !l.isMissed).length;
    final hadMaterialCount = allMaterial.where((l) => l.hadMaterial).length;
    final hadHomeworkCount = allHomework.where((l) => l.hadHomework).length;

    final overlaps = _findOverlaps(timeframe, allTimeframes);
    final hasOverlap = overlaps.isNotEmpty;

    return InkWell(
      onTap: () => _viewTimeframeGrades(context, timeframe),
      child: Container(
        color: hasOverlap
            ? Theme.of(context).colorScheme.errorContainer
                  .withValues(alpha: 0.15)
            : null,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
        child: Row(
          children: [
            _TimeframesTableCell(
              flex: 3,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      timeframe.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (hasOverlap)
                    Tooltip(
                      message: 'overlaps_with'.tr(
                        namedArgs: {
                          'timeframes': overlaps
                              .map(
                                (t) =>
                                    '${t.label} (${formatShortDate(t.startDate)} – ${formatShortDate(t.endDate)})',
                              )
                              .join(', '),
                        },
                      ),
                      child: Icon(
                        Icons.warning_amber_outlined,
                        color: Theme.of(context).colorScheme.error,
                        size: 16,
                      ),
                    ),
                ],
              ),
            ),
            _TimeframesTableCell(
              flex: 2,
              child: Text(
                formatShortDate(timeframe.startDate),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _TimeframesTableCell(
              flex: 2,
              child: Text(
                formatShortDate(timeframe.endDate),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _TimeframesTableCell(
              flex: 1,
              child: Text(
                _avgFinalGrade(grades),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _TimeframesTableCell(
              flex: 1,
              child: Text(
                _formatPercent(presentCount, allAttendance.length),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _TimeframesTableCell(
              flex: 1,
              child: Text(
                _formatPercent(hadMaterialCount, allMaterial.length),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _TimeframesTableCell(
              flex: 1,
              child: Text(
                _formatPercent(hadHomeworkCount, allHomework.length),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _viewTimeframeGrades(
    BuildContext context,
    Timeframe timeframe,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            TimeframeGradesScreen(timeframe: timeframe, groupId: groupId),
      ),
    );
  }
}

/// Header row for [_TimeframesTable]. A plain [Row] of [Expanded] cells
/// instead of [DataTable] so it never needs to scroll horizontally: cells
/// share the available width and truncate with an ellipsis rather than
/// wrapping or forcing the table wider than its container.
class _TimeframesTableHeader extends StatelessWidget {
  const _TimeframesTableHeader();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.w700);
    Widget cell(String key, int flex, {TextAlign align = TextAlign.center}) {
      return _TimeframesTableCell(
        flex: flex,
        child: Text(
          key.tr(),
          style: style,
          textAlign: align,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      child: Row(
        children: [
          cell('timeframe_label', 3, align: TextAlign.start),
          cell('start_date', 2),
          cell('end_date', 2),
          cell('average', 1),
          cell('attendance', 1),
          cell('material', 1),
          cell('homework', 1),
        ],
      ),
    );
  }
}

class _TimeframesTableCell extends StatelessWidget {
  const _TimeframesTableCell({required this.flex, required this.child});

  final int flex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: child,
      ),
    );
  }
}

/// The group's weekly timetable and the quick ways to act on it: plan the
/// next lesson it calls for, or fill a whole term from it in one go.
///
/// A group that has no timetable saved still gets suggestions, inferred from
/// the weekdays and periods its past lessons fell on; the card says so, and
/// offers to turn the guess into a real schedule.
class _LessonScheduleCard extends ConsumerWidget {
  const _LessonScheduleCard({
    required this.groupId,
    required this.schoolYearId,
    required this.categories,
    required this.archived,
    this.onSyncWebUntis,
  });

  final int groupId;
  final int? schoolYearId;
  final List<GradeCategory> categories;
  final bool archived;
  final VoidCallback? onSyncWebUntis;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheduleValue = ref.watch(groupScheduleProvider(groupId));
    final hasSavedSchedule = ref.watch(groupHasSavedScheduleProvider(groupId));
    final slots = scheduleValue.value ?? const <LessonSlotDraft>[];
    final nextLesson = ref
        .watch(upcomingLessonSuggestionsProvider(groupId))
        .value
        ?.firstOrNull;

    return Card(
      child: Padding(
        padding: appCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'lesson_schedule'.tr(),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (!archived)
                  IconButton(
                    onPressed: () => editLessonSchedule(
                      context: context,
                      ref: ref,
                      groupId: groupId,
                      categories: categories,
                    ),
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'edit_lesson_schedule'.tr(),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            if (slots.isEmpty)
              Text(
                'no_lesson_schedule_yet'.tr(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else ...[
              Wrap(
                spacing: AppSpacing.small,
                runSpacing: AppSpacing.small,
                children: [
                  for (final slot in slots)
                    Chip(
                      avatar: const Icon(Icons.schedule_outlined, size: 18),
                      label: Text(formatSlot(context, slot)),
                    ),
                ],
              ),
              if (!hasSavedSchedule) ...[
                const SizedBox(height: AppSpacing.small),
                Text(
                  'lesson_schedule_inferred'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
            if (nextLesson != null) ...[
              const SizedBox(height: AppSpacing.medium),
              Text(
                // What the button below will propose — the lesson after the
                // last one planned, not simply the next one on the calendar.
                'next_to_plan'.tr(
                  namedArgs: {
                    'date': _formatPlannedLesson(context, nextLesson),
                  },
                ),
                style: theme.textTheme.bodyMedium,
              ),
            ],
            if (!archived) ...[
              const SizedBox(height: AppSpacing.large),
              Wrap(
                spacing: AppSpacing.small,
                runSpacing: AppSpacing.small,
                children: [
                  if (onSyncWebUntis != null)
                    OutlinedButton.icon(
                      onPressed: onSyncWebUntis,
                      icon: const Icon(Icons.cloud_sync_outlined),
                      label: Text('webuntis_sync_lessons'.tr()),
                    ),
                  FilledButton.tonalIcon(
                    onPressed: () => planNextLesson(
                      context: context,
                      ref: ref,
                      groupId: groupId,
                      categories: categories,
                    ),
                    icon: const Icon(Icons.add),
                    label: Text('plan_next_lesson'.tr()),
                  ),
                  if (slots.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => fillTermWithLessons(
                        context: context,
                        ref: ref,
                        groupId: groupId,
                        schoolYearId: schoolYearId,
                        categories: categories,
                      ),
                      icon: const Icon(Icons.event_repeat_outlined),
                      label: Text('fill_term'.tr()),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatPlannedLesson(BuildContext context, PlannedLesson lesson) {
  final weekday = weekdayName(context, lesson.date.weekday);
  final date = MaterialLocalizations.of(context).formatMediumDate(lesson.date);
  final periods = formatPeriodRange(lesson.periodStart, lesson.periodEnd);
  return periods.isEmpty ? '$weekday, $date' : '$weekday, $date · $periods';
}

class _LessonCalendarCard extends ConsumerStatefulWidget {
  const _LessonCalendarCard({
    required this.groupId,
    required this.groupColor,
    required this.categories,
  });

  final int groupId;
  final Color groupColor;
  final List<GradeCategory> categories;

  @override
  ConsumerState<_LessonCalendarCard> createState() =>
      _LessonCalendarCardState();
}

class _LessonCalendarCardState extends ConsumerState<_LessonCalendarCard> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = normalizeLessonDate(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final lessonEntryCategoriesValue = ref.watch(
      lessonEntryCategoriesProvider(widget.groupId),
    );
    final lessonEntryCategories =
        lessonEntryCategoriesValue.value ?? const <DateTime, Set<String>>{};
    final weekdayStyle = Theme.of(context).textTheme.labelMedium!
        .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);

    return Card(
      child: Padding(
        padding: appCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'lesson_calendar'.tr(),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                FilledButton.tonal(
                  onPressed: () => context.push(
                    _lessonModeLocation(
                      groupId: widget.groupId,
                      date: DateTime.now(),
                    ),
                  ),
                  child: Text('today'.tr()),
                ),
                const SizedBox(width: AppSpacing.medium),
                if (lessonEntryCategoriesValue.isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            // table_calendar's ink needs an ancestor from the legacy material
            // library; the card around it is material_ui's.
            legacy.Material(
              type: legacy.MaterialType.transparency,
              child: TableCalendar<String>(
                locale: context.locale.toLanguageTag(),
                firstDay: DateTime.utc(2020),
                lastDay: DateTime.utc(2100, 12, 31),
                focusedDay: _focusedDay,
                startingDayOfWeek: _firstDayOfWeek(context),
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: weekdayStyle,
                  weekendStyle: weekdayStyle,
                ),
                availableCalendarFormats: const {CalendarFormat.month: 'Month'},
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                eventLoader: (day) => [
                  for (final category in _categoriesForDay(
                    lessonEntryCategories: lessonEntryCategories,
                    day: day,
                  ))
                    category.id,
                ],
                calendarFormat: CalendarFormat.month,
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
                calendarBuilders: CalendarBuilders<String>(
                  markerBuilder: (context, day, events) {
                    if (events.isEmpty) {
                      return null;
                    }

                    final categoriesForDay = _categoriesForDay(
                      lessonEntryCategories: lessonEntryCategories,
                      day: day,
                    );
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 4,
                          children: [
                            for (final category in categoriesForDay)
                              _LessonCalendarMarker(
                                color: colorForCategoryId(
                                  categoryId: category.id,
                                  categories: widget.categories,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                calendarStyle: CalendarStyle(
                  outsideDaysVisible: false,
                  canMarkersOverflow: false,
                  selectedDecoration: BoxDecoration(
                    color: widget.groupColor,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: widget.groupColor.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                ),
                onPageChanged: (focusedDay) {
                  setState(() => _focusedDay = normalizeLessonDate(focusedDay));
                },
                onDaySelected: (selectedDay, focusedDay) async {
                  final normalizedSelectedDay = normalizeLessonDate(
                    selectedDay,
                  );
                  setState(() {
                    _selectedDay = normalizedSelectedDay;
                    _focusedDay = normalizeLessonDate(focusedDay);
                  });
                  await _openLessonForDay(
                    context: context,
                    selectedDay: normalizedSelectedDay,
                    lessonEntryCategories: lessonEntryCategories,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The locale's first day of the week, which [TableCalendar] does not look
  /// up by itself.
  StartingDayOfWeek _firstDayOfWeek(BuildContext context) {
    final sundayBased = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    // StartingDayOfWeek starts on Monday, the localizations on Sunday.
    return StartingDayOfWeek.values[(sundayBased + 6) % 7];
  }

  List<GradeCategory> _categoriesForDay({
    required Map<DateTime, Set<String>> lessonEntryCategories,
    required DateTime day,
  }) {
    final categoryIds =
        lessonEntryCategories[normalizeLessonDate(day)] ?? const <String>{};
    final categoriesById = {
      for (final category in widget.categories) category.id: category,
    };
    final categories = <GradeCategory>[
      for (final category in widget.categories)
        if (categoryIds.contains(category.id)) category,
    ];

    for (final categoryId in categoryIds) {
      if (categoriesById.containsKey(categoryId)) {
        continue;
      }
      categories.add(
        GradeCategory(
          id: categoryId,
          name: categoryNameFor(
            categoryId: categoryId,
            categories: widget.categories,
          ),
          weight: 1,
          colorHex: colorToHex(
            colorForCategoryId(
              categoryId: categoryId,
              categories: widget.categories,
            ),
          ),
        ),
      );
    }

    return categories;
  }

  Future<void> _openLessonForDay({
    required BuildContext context,
    required DateTime selectedDay,
    required Map<DateTime, Set<String>> lessonEntryCategories,
  }) async {
    final categoriesForDay = _categoriesForDay(
      lessonEntryCategories: lessonEntryCategories,
      day: selectedDay,
    );
    String? categoryId;

    if (categoriesForDay.length == 1) {
      categoryId = categoriesForDay.single.id;
    } else if (categoriesForDay.length > 1) {
      final selectedCategory = await showDialog<GradeCategory>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('grade_category'.tr()),
          contentPadding: const EdgeInsets.fromLTRB(0, AppSpacing.medium, 0, 0),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final category in categoriesForDay)
                ListTile(
                  leading: _LessonCalendarMarker(
                    color: colorForCategoryId(
                      categoryId: category.id,
                      categories: widget.categories,
                    ),
                    size: 12,
                  ),
                  title: Text(category.name),
                  onTap: () => Navigator.of(dialogContext).pop(category),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('cancel'.tr()),
            ),
          ],
        ),
      );
      if (selectedCategory == null || !context.mounted) {
        return;
      }
      categoryId = selectedCategory.id;
    }

    context.push(
      _lessonModeLocation(
        groupId: widget.groupId,
        date: selectedDay,
        categoryId: categoryId,
      ),
    );
  }
}

class _LessonCalendarMarker extends StatelessWidget {
  const _LessonCalendarMarker({required this.color, this.size = 6});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _GroupListsCard extends StatelessWidget {
  const _GroupListsCard({
    required this.groupId,
    required this.activeListsValue,
    required this.archivedListsValue,
    required this.progress,
    required this.onAddList,
    required this.onEditList,
    required this.onArchiveList,
    required this.onUnarchiveList,
    required this.onDeleteList,
    required this.onDeleteListDirect,
  });

  final int groupId;
  final AsyncValue<List<Checklist>> activeListsValue;
  final AsyncValue<List<Checklist>> archivedListsValue;
  final Map<int, ListProgress> progress;
  final VoidCallback? onAddList;
  final ValueChanged<Checklist> onEditList;
  final ValueChanged<Checklist> onArchiveList;
  final ValueChanged<Checklist> onUnarchiveList;
  final ValueChanged<Checklist> onDeleteList;
  final ValueChanged<Checklist> onDeleteListDirect;

  @override
  Widget build(BuildContext context) {
    final activeLists = activeListsValue.value ?? const <Checklist>[];
    final archivedLists = archivedListsValue.value ?? const <Checklist>[];

    return Card(
      child: Padding(
        padding: appCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'lists'.tr(),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (onAddList != null)
                  FilledButton.tonalIcon(
                    onPressed: onAddList,
                    icon: const Icon(Icons.add),
                    label: Text('new_list'.tr()),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            if (activeListsValue.isLoading || archivedListsValue.isLoading)
              const Center(child: CircularProgressIndicator(strokeWidth: 2))
            else if (activeLists.isEmpty && archivedLists.isEmpty)
              Text('empty_lists'.tr())
            else ...[
              for (final list in activeLists)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.small),
                  child: Dismissible(
                    key: ValueKey('group-list-${list.id}'),
                    direction: DismissDirection.horizontal,
                    background: SwipeActionBackground(
                      alignment: Alignment.centerLeft,
                      icon: Icons.archive_outlined,
                      label: 'archive'.tr(),
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .secondaryContainer,
                      foregroundColor: Theme.of(context)
                          .colorScheme
                          .onSecondaryContainer,
                    ),
                    secondaryBackground: SwipeActionBackground(
                      alignment: Alignment.centerRight,
                      icon: Icons.delete_outline,
                      label: 'delete'.tr(),
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .errorContainer,
                      foregroundColor: Theme.of(context)
                          .colorScheme
                          .onErrorContainer,
                    ),
                    confirmDismiss: (direction) async {
                      switch (direction) {
                        case DismissDirection.startToEnd:
                          return true;
                        case DismissDirection.endToStart:
                          return showConfirmDialog(
                            context: context,
                            title: 'confirm_delete'.tr(
                              namedArgs: {'name': list.name},
                            ),
                            body: list.name,
                          );
                        case DismissDirection.none:
                        case DismissDirection.down:
                        case DismissDirection.up:
                        case DismissDirection.horizontal:
                        case DismissDirection.vertical:
                          return false;
                      }
                    },
                    onDismissed: (direction) {
                      switch (direction) {
                        case DismissDirection.startToEnd:
                          onArchiveList(list);
                          return;
                        case DismissDirection.endToStart:
                          onDeleteListDirect(list);
                          return;
                        case DismissDirection.none:
                        case DismissDirection.down:
                        case DismissDirection.up:
                        case DismissDirection.horizontal:
                        case DismissDirection.vertical:
                          return;
                      }
                    },
                    child: SurfaceListTile(
                      onTap: () =>
                          context.push('/groups/$groupId/lists/${list.id}'),
                      title: Text(
                        '${list.name} (${(progress[list.id]?.checked ?? 0)}/${(progress[list.id]?.total ?? 0)})',
                      ),
                      trailing: PopupMenuButton<_GroupListAction>(
                        onSelected: (action) {
                          switch (action) {
                            case _GroupListAction.edit:
                              onEditList(list);
                              return;
                            case _GroupListAction.archive:
                              onArchiveList(list);
                              return;
                            case _GroupListAction.unarchive:
                              onUnarchiveList(list);
                              return;
                            case _GroupListAction.delete:
                              onDeleteList(list);
                              return;
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: _GroupListAction.edit,
                            child: Text('edit'.tr()),
                          ),
                          PopupMenuItem(
                            value: _GroupListAction.archive,
                            child: Text('archive'.tr()),
                          ),
                          PopupMenuItem(
                            value: _GroupListAction.delete,
                            child: Text('delete'.tr()),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (archivedLists.isNotEmpty) ...[
                const Divider(height: AppSpacing.xxLarge),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text('${'archived'.tr()} (${archivedLists.length})'),
                  children: [
                    for (final list in archivedLists)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.small,
                        ),
                        child: SurfaceListTile(
                          onTap: () =>
                              context.push('/groups/$groupId/lists/${list.id}'),
                          title: Text(
                            '${list.name} (${(progress[list.id]?.checked ?? 0)}/${(progress[list.id]?.total ?? 0)})',
                          ),
                          trailing: PopupMenuButton<_GroupListAction>(
                            onSelected: (action) {
                              switch (action) {
                                case _GroupListAction.edit:
                                case _GroupListAction.archive:
                                  return;
                                case _GroupListAction.unarchive:
                                  onUnarchiveList(list);
                                  return;
                                case _GroupListAction.delete:
                                  onDeleteList(list);
                                  return;
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: _GroupListAction.unarchive,
                                child: Text('unarchive'.tr()),
                              ),
                              PopupMenuItem(
                                value: _GroupListAction.delete,
                                child: Text('delete'.tr()),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _GroupNotesCard extends StatelessWidget {
  const _GroupNotesCard({
    required this.activeNotesValue,
    required this.archivedNotesValue,
    required this.students,
    required this.onEditNote,
    required this.onToggleNote,
    required this.onArchiveNote,
    required this.onUnarchiveNote,
    required this.onDeleteNote,
    required this.onDeleteNoteDirect,
    required this.onAddNote,
  });

  final AsyncValue<List<TeacherNote>> activeNotesValue;
  final AsyncValue<List<TeacherNote>> archivedNotesValue;
  final List<Student> students;
  final ValueChanged<TeacherNote> onEditNote;
  final ValueChanged<TeacherNote> onToggleNote;
  final ValueChanged<TeacherNote> onArchiveNote;
  final ValueChanged<TeacherNote> onUnarchiveNote;
  final ValueChanged<TeacherNote> onDeleteNote;
  final ValueChanged<TeacherNote> onDeleteNoteDirect;
  final VoidCallback? onAddNote;

  @override
  Widget build(BuildContext context) {
    final activeNotes = activeNotesValue.value ?? const <TeacherNote>[];
    final archivedNotes = archivedNotesValue.value ?? const <TeacherNote>[];
    final studentsById = {for (final student in students) student.id: student};
    final dateFormat = DateFormat.yMMMd(context.locale.toLanguageTag());

    return Card(
      child: Padding(
        padding: appCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'notes'.tr(),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (onAddNote != null)
                  FilledButton.tonalIcon(
                    onPressed: onAddNote,
                    icon: const Icon(Icons.add),
                    label: Text('add_group_note'.tr()),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            if (activeNotesValue.isLoading || archivedNotesValue.isLoading)
              const Center(child: CircularProgressIndicator(strokeWidth: 2))
            else if (activeNotes.isEmpty && archivedNotes.isEmpty)
              Text('empty_group_notes'.tr())
            else ...[
              for (final note in activeNotes)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.small),
                  child: Dismissible(
                    key: ValueKey('group-note-${note.id}'),
                    direction: DismissDirection.horizontal,
                    background: SwipeActionBackground(
                      alignment: Alignment.centerLeft,
                      icon: Icons.archive_outlined,
                      label: 'archive'.tr(),
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .secondaryContainer,
                      foregroundColor: Theme.of(context)
                          .colorScheme
                          .onSecondaryContainer,
                    ),
                    secondaryBackground: SwipeActionBackground(
                      alignment: Alignment.centerRight,
                      icon: Icons.delete_outline,
                      label: 'delete'.tr(),
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .errorContainer,
                      foregroundColor: Theme.of(context)
                          .colorScheme
                          .onErrorContainer,
                    ),
                    confirmDismiss: (direction) async {
                      switch (direction) {
                        case DismissDirection.startToEnd:
                          return true;
                        case DismissDirection.endToStart:
                          return showConfirmDialog(
                            context: context,
                            title: 'confirm_delete'.tr(
                              namedArgs: {'name': 'note_body'.tr()},
                            ),
                            body: note.body,
                          );
                        case DismissDirection.none:
                        case DismissDirection.down:
                        case DismissDirection.up:
                        case DismissDirection.horizontal:
                        case DismissDirection.vertical:
                          return false;
                      }
                    },
                    onDismissed: (direction) {
                      switch (direction) {
                        case DismissDirection.startToEnd:
                          onArchiveNote(note);
                          return;
                        case DismissDirection.endToStart:
                          onDeleteNoteDirect(note);
                          return;
                        case DismissDirection.none:
                        case DismissDirection.down:
                        case DismissDirection.up:
                        case DismissDirection.horizontal:
                        case DismissDirection.vertical:
                          return;
                      }
                    },
                    child: _GroupNoteTile(
                      note: note,
                      linkedStudents: [
                        for (final studentId in noteStudentIds(note))
                          if (studentsById[studentId] != null)
                            studentsById[studentId]!,
                      ],
                      dateFormat: dateFormat,
                      onTap: () => onEditNote(note),
                      onSelected: (action) {
                        switch (action) {
                          case _GroupNoteAction.edit:
                            onEditNote(note);
                            return;
                          case _GroupNoteAction.toggle:
                            onToggleNote(note);
                            return;
                          case _GroupNoteAction.archive:
                            onArchiveNote(note);
                            return;
                          case _GroupNoteAction.unarchive:
                            onUnarchiveNote(note);
                            return;
                          case _GroupNoteAction.delete:
                            onDeleteNote(note);
                            return;
                        }
                      },
                    ),
                  ),
                ),
              if (archivedNotes.isNotEmpty) ...[
                const Divider(height: AppSpacing.xxLarge),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text('${'archived'.tr()} (${archivedNotes.length})'),
                  children: [
                    for (final note in archivedNotes)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.small,
                        ),
                        child: _GroupNoteTile(
                          note: note,
                          linkedStudents: [
                            for (final studentId in noteStudentIds(note))
                              if (studentsById[studentId] != null)
                                studentsById[studentId]!,
                          ],
                          dateFormat: dateFormat,
                          archived: true,
                          onTap: () => onEditNote(note),
                          onSelected: (action) {
                            switch (action) {
                              case _GroupNoteAction.edit:
                              case _GroupNoteAction.toggle:
                              case _GroupNoteAction.archive:
                                return;
                              case _GroupNoteAction.unarchive:
                                onUnarchiveNote(note);
                                return;
                              case _GroupNoteAction.delete:
                                onDeleteNote(note);
                                return;
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _GroupNoteTile extends StatelessWidget {
  const _GroupNoteTile({
    required this.note,
    required this.linkedStudents,
    required this.dateFormat,
    required this.onTap,
    required this.onSelected,
    this.archived = false,
  });

  final TeacherNote note;
  final List<Student> linkedStudents;
  final DateFormat dateFormat;
  final bool archived;
  final VoidCallback onTap;
  final ValueChanged<_GroupNoteAction> onSelected;

  @override
  Widget build(BuildContext context) {
    return SurfaceListTile(
      onTap: onTap,
      leading: linkedStudents.isEmpty
          ? null
          : linkedStudents.length == 1
          ? StudentAvatar(student: linkedStudents.first, size: 32)
          : CircleAvatar(child: Text('${linkedStudents.length}')),
      title: Text(note.body, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(dateFormat.format(note.createdAt)),
          if (linkedStudents.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.small,
              children: [
                for (final student in linkedStudents)
                  StudentLinkChip(student: student),
              ],
            ),
          ],
          if (note.isTodo) Text(note.todoDone ? 'done'.tr() : 'todo'.tr()),
        ],
      ),
      trailing: PopupMenuButton<_GroupNoteAction>(
        onSelected: onSelected,
        itemBuilder: (_) => archived
            ? [
                PopupMenuItem(
                  value: _GroupNoteAction.unarchive,
                  child: Text('unarchive'.tr()),
                ),
                PopupMenuItem(
                  value: _GroupNoteAction.delete,
                  child: Text('delete'.tr()),
                ),
              ]
            : [
                PopupMenuItem(
                  value: _GroupNoteAction.edit,
                  child: Text('edit'.tr()),
                ),
                if (note.isTodo)
                  PopupMenuItem(
                    value: _GroupNoteAction.toggle,
                    child: Text(note.todoDone ? 'todo'.tr() : 'done'.tr()),
                  ),
                PopupMenuItem(
                  value: _GroupNoteAction.archive,
                  child: Text('archive'.tr()),
                ),
                PopupMenuItem(
                  value: _GroupNoteAction.delete,
                  child: Text('delete'.tr()),
                ),
              ],
      ),
    );
  }
}

enum _StudentViewMode { list, seatingPlan }

class _StudentsSection extends ConsumerStatefulWidget {
  const _StudentsSection({
    required this.students,
    required this.sortField,
    required this.gradeScaleEntries,
    required this.categories,
    required this.averagesValue,
    required this.categoryAveragesValue,
    required this.onAddStudent,
    required this.onBatchCreateStudents,
    required this.onImportStudents,
    required this.onCopyStudents,
    required this.onSyncWebUntisStudents,
    required this.webUntisLink,
    required this.onChangeWebUntisLink,
    required this.groupId,
    required this.groupName,
  });

  final List<Student> students;
  final StudentSortField sortField;
  final List<GradeScaleEntry> gradeScaleEntries;
  final List<GradeCategory> categories;
  final AsyncValue<Map<int, double>> averagesValue;
  final AsyncValue<Map<int, Map<String, double>>> categoryAveragesValue;
  final VoidCallback? onAddStudent;
  final VoidCallback? onBatchCreateStudents;
  final VoidCallback? onImportStudents;

  /// Takes the students of another group over into this one.
  final VoidCallback? onCopyStudents;

  /// Names the class on anything the section hands out, such as an exported
  /// seating plan.
  final String groupName;
  final VoidCallback? onSyncWebUntisStudents;

  /// What the group stands for in WebUntis, `null` when not linked.
  final WebUntisGroupLink? webUntisLink;
  final VoidCallback? onChangeWebUntisLink;
  final int groupId;

  @override
  ConsumerState<_StudentsSection> createState() => _StudentsSectionState();
}

class _StudentsSectionState extends ConsumerState<_StudentsSection> {
  _StudentViewMode _viewMode = _StudentViewMode.list;
  SeatingPlan? _activePlan;
  bool _editMode = false;
  bool _showRelationLines = true;
  bool _showFitColors = true;

  Future<void> _ensureActivePlan() async {
    final repo = ref.read(seatingPlanRepositoryProvider);
    var plan = await repo.getDefaultOrFirstPlan(widget.groupId);
    if (plan == null) {
      final id = await repo.createPlan(
        groupId: widget.groupId,
        name: 'default_seating_plan_name'.tr(),
        columns: 6,
      );
      final plans = await repo.watchPlansForGroup(widget.groupId).first;
      plan = plans.where((p) => p.id == id).firstOrNull;
    }
    if (plan == null || !mounted) return;
    setState(() {
      final planChanged = _activePlan?.id != plan!.id;
      _activePlan = plan;
      if (planChanged) _editMode = false;
    });
    await repo.initializePositionsForPlan(
      planId: plan.id,
      students: widget.students,
      columns: plan.columns,
    );
  }

  /// Rearranges the class over the seats the plan already uses so that fewer
  /// seating rules are broken.
  Future<void> _suggestSeating(BuildContext context) async {
    final plan = _activePlan;
    if (plan == null) return;

    final positions =
        ref.read(seatingPlanPositionsProvider(plan.id)).value ??
        const <int, ({int col, int row})>{};
    final relations =
        ref.read(groupStudentRelationsProvider(widget.groupId)).value ??
        const <StudentRelation>[];
    final suggestion = suggestSeating(
      relations: relations,
      positions: positions,
    );

    final messenger = ScaffoldMessenger.of(context);
    if (mapEquals(suggestion, positions)) {
      messenger.showSnackBar(
        SnackBar(content: Text('seating_suggestion_none'.tr())),
      );
      return;
    }

    final repository = ref.read(seatingPlanRepositoryProvider);
    try {
      await repository.applyPositions(planId: plan.id, positions: suggestion);
    } on Object catch (error, stackTrace) {
      if (context.mounted) {
        showErrorSnackBar(
          context,
          'generic_error'.tr(),
          error: error,
          stackTrace: stackTrace,
        );
      }
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text('seating_suggestion_applied'.tr()),
        action: SnackBarAction(
          label: 'undo'.tr(),
          // Rearranging the whole class is a big step to take on one tap, so
          // keep the seating it replaced one tap away.
          onPressed: () {
            repository.applyPositions(planId: plan.id, positions: positions);
          },
        ),
      ),
    );
  }

  /// Shows the active plan across the whole screen, zoomed to fit.
  void _openFullscreen(BuildContext context) {
    final plan = _activePlan;
    if (plan == null) return;
    unawaited(
      showSeatingPlanFullscreen(
        context: context,
        title: plan.name,
        builder: (_) => _SeatingPlanView(
          plan: plan,
          students: widget.students,
          editMode: false,
          showRelationLines: _showRelationLines,
          showFitColors: _showFitColors,
          onChipTap: (student) => context.push('/students/${student.id}'),
        ),
      ),
    );
  }

  /// Writes the plan out as a printable PDF and hands it to the teacher.
  Future<void> _exportSeatingPlanPdf(BuildContext context) async {
    final plan = _activePlan;
    if (plan == null) return;

    final positions =
        ref.read(seatingPlanPositionsProvider(plan.id)).value ??
        const <int, ({int col, int row})>{};
    final nameById = {
      for (final student in widget.students)
        student.id: studentDisplayName(
          firstName: student.firstName,
          lastName: student.lastName,
          callName: student.callName,
          sortField: widget.sortField,
        ),
    };

    final messenger = ScaffoldMessenger.of(context);
    final session = ref.read(appSessionProvider);
    try {
      final bytes = await buildSeatingPlanPdf(
        title: widget.groupName,
        subtitle: plan.name,
        nameById: nameById,
        positions: positions,
        unplacedLabel: 'unplaced_students'.tr(),
      );
      final filename = _seatingPlanFilename(widget.groupName, plan.name);
      final file = File('${(await getTemporaryDirectory()).path}/$filename');
      await file.writeAsBytes(bytes);

      final saved = await shareOrSaveFile(
        file: file,
        filename: filename,
        mimeType: 'application/pdf',
        subject: filename,
        saveWithDialog: (bytes) async {
          session.suspendBackgroundLock();
          try {
            return await saveBytesWithDialog(
              fileName: filename,
              bytes: bytes,
              extensions: const ['pdf'],
              mimeType: 'application/pdf',
            );
          } finally {
            session.resumeBackgroundLock();
          }
        },
      );
      if (saved) {
        messenger.showSnackBar(SnackBar(content: Text('export_success'.tr())));
      }
    } on Object catch (error, stackTrace) {
      developer.log(
        'Seating plan export failed',
        name: 'classi.group_detail',
        error: error,
        stackTrace: stackTrace,
      );
      messenger.showSnackBar(SnackBar(content: Text('export_failed'.tr())));
    }
  }

  Future<void> _openPlanSelector(BuildContext context) async {
    final selected = await showSeatingPlanSelectorSheet(
      context: context,
      groupId: widget.groupId,
      activePlan: _activePlan,
    );
    if (!mounted) return;
    if (selected != null) {
      setState(() {
        _activePlan = selected;
        _editMode = false;
      });
      await ref
          .read(seatingPlanRepositoryProvider)
          .initializePositionsForPlan(
            planId: selected.id,
            students: widget.students,
            columns: selected.columns,
          );
    } else {
      // The active plan may have been deleted — reload the next available plan.
      await _ensureActivePlan();
    }
  }

  @override
  Widget build(BuildContext context) {
    final averages = widget.averagesValue.value ?? const <int, double>{};
    final categoryAverages =
        widget.categoryAveragesValue.value ??
        const <int, Map<String, double>>{};

    return Card(
      child: Padding(
        padding: appCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'students'.tr(),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (widget.students.isNotEmpty)
                  SegmentedButton<_StudentViewMode>(
                    segments: [
                      ButtonSegment(
                        value: _StudentViewMode.list,
                        icon: const Icon(Icons.list),
                        tooltip: 'list_view'.tr(),
                      ),
                      ButtonSegment(
                        value: _StudentViewMode.seatingPlan,
                        icon: const Icon(Icons.grid_view_outlined),
                        tooltip: 'seating_plan'.tr(),
                      ),
                    ],
                    selected: {_viewMode},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) {
                      final mode = selection.first;
                      setState(() => _viewMode = mode);
                      if (mode == _StudentViewMode.seatingPlan &&
                          _activePlan == null) {
                        _ensureActivePlan();
                      }
                    },
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            if (_viewMode == _StudentViewMode.list) ...[
              Wrap(
                spacing: AppSpacing.small,
                runSpacing: AppSpacing.small,
                children: [
                  if (widget.onAddStudent != null)
                    FilledButton.tonalIcon(
                      onPressed: widget.onAddStudent,
                      icon: const Icon(Icons.person_add_alt_1),
                      label: Text('add_student'.tr()),
                    ),
                  if (widget.onBatchCreateStudents != null)
                    OutlinedButton.icon(
                      onPressed: widget.onBatchCreateStudents,
                      icon: const Icon(Icons.group_add_outlined),
                      label: Text('batch_create_students'.tr()),
                    ),
                  if (widget.onImportStudents != null)
                    OutlinedButton.icon(
                      onPressed: widget.onImportStudents,
                      icon: const Icon(Icons.upload_file_outlined),
                      label: Text('import_webuntis'.tr()),
                    ),
                  if (widget.onCopyStudents != null)
                    OutlinedButton.icon(
                      onPressed: widget.onCopyStudents,
                      icon: const Icon(Icons.content_copy_outlined),
                      label: Text('copy_students_from_group'.tr()),
                    ),
                  if (widget.onSyncWebUntisStudents != null)
                    OutlinedButton.icon(
                      onPressed: widget.onSyncWebUntisStudents,
                      icon: const Icon(Icons.cloud_download_outlined),
                      label: Text('webuntis_import_students'.tr()),
                    ),
                  if (widget.onChangeWebUntisLink != null)
                    ActionChip(
                      onPressed: widget.onChangeWebUntisLink,
                      avatar: Icon(
                        widget.webUntisLink == null
                            ? Icons.link_off
                            : Icons.cloud_sync_outlined,
                        size: 18,
                      ),
                      label: Text(
                        switch (widget.webUntisLink) {
                          null => 'webuntis_link_none',
                          final link when link.isCourse =>
                            'webuntis_link_course',
                          _ => 'webuntis_link_class',
                        }.tr(),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.medium),
              if (widget.students.isEmpty)
                Text('empty_students'.tr())
              else
                AdaptiveGrid(
                  minItemWidth: 380,
                  children: [
                    for (final student in widget.students)
                      Builder(
                        builder: (context) {
                          final average = averages[student.id];
                          final perCategory =
                              categoryAverages[student.id] ?? const {};
                          return SurfaceListTile(
                            onTap: () =>
                                context.push('/students/${student.id}'),
                            leading: StudentAvatar(student: student),
                            title: WebUntisLinkedTitle(
                              title: Text(
                                studentDisplayName(
                                  firstName: student.firstName,
                                  lastName: student.lastName,
                                  callName: student.callName,
                                  sortField: widget.sortField,
                                ),
                              ),
                              linked: student.webuntisStudentId != null,
                              tooltip: 'webuntis_student_linked',
                            ),
                            subtitle:
                                student.originNote == null &&
                                    perCategory.isEmpty
                                ? null
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (student.originNote != null)
                                        Text(student.originNote!),
                                      if (perCategory.isNotEmpty) ...[
                                        if (student.originNote != null)
                                          const SizedBox(height: 6),
                                        Wrap(
                                          spacing: AppSpacing.small,
                                          runSpacing: AppSpacing.small,
                                          children: [
                                            for (final category
                                                in widget.categories)
                                              if (perCategory[category.id]
                                                  case final value?)
                                                _CategoryAverageChip(
                                                  label:
                                                      '${category.name}: ${gradeLabelForNumericValue(value, widget.gradeScaleEntries)}',
                                                  color: colorForCategory(
                                                    category,
                                                  ),
                                                ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                            trailing: average == null
                                ? null
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'average'.tr(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                      Text(
                                        gradeLabelForNumericValue(
                                          average,
                                          widget.gradeScaleEntries,
                                        ),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ],
                                  ),
                          );
                        },
                      ),
                  ],
                ),
            ] else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _activePlan?.name ?? 'seating_plan'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.rule_outlined),
                        tooltip: 'seating_rules'.tr(),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => showSeatingRulesSheet(
                          context: context,
                          groupId: widget.groupId,
                          students: widget.students,
                        ),
                      ),
                      if (_activePlan != null) ...[
                        IconButton(
                          isSelected: _showRelationLines,
                          icon: const Icon(Icons.polyline_outlined),
                          selectedIcon: const Icon(Icons.polyline),
                          tooltip: _showRelationLines
                              ? 'hide_seating_rule_lines'.tr()
                              : 'show_seating_rule_lines'.tr(),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(
                            () => _showRelationLines = !_showRelationLines,
                          ),
                        ),
                        IconButton(
                          isSelected: _showFitColors,
                          icon: const Icon(Icons.palette_outlined),
                          selectedIcon: const Icon(Icons.palette),
                          tooltip: _showFitColors
                              ? 'hide_seating_fit_colors'.tr()
                              : 'show_seating_fit_colors'.tr(),
                          visualDensity: VisualDensity.compact,
                          onPressed: () =>
                              setState(() => _showFitColors = !_showFitColors),
                        ),
                        IconButton(
                          icon: const Icon(Icons.fullscreen),
                          tooltip: 'fullscreen'.tr(),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _openFullscreen(context),
                        ),
                        IconButton(
                          icon: Icon(
                            _editMode ? Icons.check : Icons.edit_outlined,
                          ),
                          tooltip: _editMode ? 'done'.tr() : 'edit_layout'.tr(),
                          visualDensity: VisualDensity.compact,
                          onPressed: () =>
                              setState(() => _editMode = !_editMode),
                        ),
                        // The occasional actions live in a menu; the row is
                        // already carrying three toggles on a phone.
                        PopupMenuButton<_SeatingPlanAction>(
                          icon: const Icon(Icons.more_vert),
                          tooltip: 'more'.tr(),
                          onSelected: (action) => switch (action) {
                            _SeatingPlanAction.suggest => _suggestSeating(
                              context,
                            ),
                            _SeatingPlanAction.exportPdf =>
                              _exportSeatingPlanPdf(context),
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: _SeatingPlanAction.suggest,
                              child: ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.auto_awesome_outlined,
                                ),
                                title: Text('suggest_seating'.tr()),
                              ),
                            ),
                            PopupMenuItem(
                              value: _SeatingPlanAction.exportPdf,
                              child: ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.picture_as_pdf_outlined,
                                ),
                                title: Text('export_seating_plan_pdf'.tr()),
                              ),
                            ),
                          ],
                        ),
                      ],
                      OutlinedButton.icon(
                        onPressed: () => _openPlanSelector(context),
                        icon: const Icon(Icons.tune_outlined, size: 18),
                        label: Text('seating_plans'.tr()),
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.medium),
              if (_activePlan == null)
                Center(
                  child: OutlinedButton.icon(
                    onPressed: () => _openPlanSelector(context),
                    icon: const Icon(Icons.add),
                    label: Text('add_seating_plan'.tr()),
                  ),
                )
              else
                _SeatingPlanView(
                  plan: _activePlan!,
                  students: widget.students,
                  editMode: _editMode,
                  showRelationLines: _showRelationLines,
                  showFitColors: _showFitColors,
                  onChipTap: (student) =>
                      context.push('/students/${student.id}'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _SeatingPlanAction { suggest, exportPdf }

/// A file name a teacher can find again, e.g. `8A-Fensterreihe.pdf`.
String _seatingPlanFilename(String groupName, String planName) {
  String clean(String value) => value
      .replaceAll(RegExp(r'[^\w\s-]'), '')
      .trim()
      .replaceAll(RegExp(r'\s+'), '-');

  final parts = [
    clean(groupName),
    clean(planName),
  ].where((part) => part.isNotEmpty);
  return '${parts.isEmpty ? 'seating-plan' : parts.join('-')}.pdf';
}

class _SeatingPlanView extends ConsumerWidget {
  const _SeatingPlanView({
    required this.plan,
    required this.students,
    required this.editMode,
    required this.showRelationLines,
    required this.showFitColors,
    required this.onChipTap,
  });

  final SeatingPlan plan;
  final List<Student> students;
  final bool editMode;

  /// Whether to connect the pairs a rule names with a line.
  final bool showRelationLines;

  /// Whether to tint seats green or red by how well they fit the rules.
  final bool showFitColors;
  final void Function(Student student) onChipTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final positionsValue = ref.watch(seatingPlanPositionsProvider(plan.id));
    final positions =
        positionsValue.value ?? const <int, ({int col, int row})>{};
    final relations =
        ref.watch(groupStudentRelationsProvider(plan.groupId)).value ??
        const <StudentRelation>[];
    final sortField = ref.watch(studentSortFieldProvider);

    final fits = calculateSeatingFit(
      relations: relations,
      positions: positions,
    );
    final nameById = {
      for (final student in students)
        student.id: studentDisplayName(
          firstName: student.firstName,
          lastName: student.lastName,
          callName: student.callName,
          sortField: sortField,
        ),
    };

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.small),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SeatingPlanGrid(
            students: students,
            columns: plan.columns,
            positions: positions,
            editMode: editMode,
            fitScores: showFitColors
                ? {
                    for (final entry in fits.entries)
                      entry.key: entry.value.score,
                  }
                : null,
            fitTooltipBuilder: (student) =>
                _fitTooltip(fits[student.id], nameById),
            relationLines: showRelationLines
                ? [
                    for (final relation in relations)
                      (
                        studentAId: relation.studentAId,
                        studentBId: relation.studentBId,
                        isPositive: relation.isPositive,
                      ),
                  ]
                : const [],
            onChipTap: onChipTap,
            onPositionChanged: (studentId, col, row) async {
              // The grid redraws from the position stream, so a write that
              // fails silently reads as a plan that has stopped accepting
              // edits. Say so instead.
              try {
                await ref
                    .read(seatingPlanRepositoryProvider)
                    .moveStudent(
                      planId: plan.id,
                      studentId: studentId,
                      col: col,
                      row: row,
                    );
              } on Object catch (error, stackTrace) {
                // A write that fails on a library handle the session has
                // outlived leaves every stream on this screen dead. Have the
                // session check the library so the next tap works, rather
                // than leaving the plan frozen until the app restarts.
                unawaited(ref.read(appSessionProvider).refreshIfChanged());
                if (context.mounted) {
                  showErrorSnackBar(
                    context,
                    'generic_error'.tr(),
                    error: error,
                    stackTrace: stackTrace,
                  );
                }
              }
            },
          ),
          if (relations.isNotEmpty && showFitColors) ...[
            const SizedBox(height: AppSpacing.medium),
            const SeatingFitLegend(),
          ],
        ],
      ),
    );
  }

  /// Names the classmates in range that made a seat green or red.
  String? _fitTooltip(SeatingFit? fit, Map<int, String> nameById) {
    if (fit == null) return null;

    String names(List<int> studentIds) => studentIds
        .toSet()
        .map((id) => nameById[id] ?? 'unknown_student'.tr())
        .join(', ');

    final lines = [
      if (fit.supportingStudentIds.isNotEmpty)
        'seating_fit_sits_with'.tr(
          namedArgs: {'names': names(fit.supportingStudentIds)},
        ),
      if (fit.conflictingStudentIds.isNotEmpty)
        'seating_fit_conflicts_with'.tr(
          namedArgs: {'names': names(fit.conflictingStudentIds)},
        ),
    ];
    return lines.isEmpty ? null : lines.join('\n');
  }
}

class _CategoryAverageChip extends StatelessWidget {
  const _CategoryAverageChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.small),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                // The dot carries the category's color; as text it can be
                // unreadable on a dark theme.
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _GroupListAction { edit, archive, unarchive, delete }

enum _GroupNoteAction { edit, toggle, archive, unarchive, delete }

// ---------------------------------------------------------------------------
// Sessions overview card
// ---------------------------------------------------------------------------

class _SessionsOverviewCard extends StatelessWidget {
  const _SessionsOverviewCard({
    required this.groupId,
    required this.categories,
    required this.gradeScaleEntries,
    required this.sessionSummariesValue,
    required this.archived,
    required this.onAddSession,
    required this.onEditSession,
    required this.onDeleteSession,
    required this.onSetCancelled,
    required this.cancelled,
    this.onSyncWebUntis,
  });

  final int groupId;
  final List<GradeCategory> categories;
  final List<GradeScaleEntry> gradeScaleEntries;
  final AsyncValue<List<SessionSummary>> sessionSummariesValue;
  final bool archived;
  final VoidCallback? onAddSession;

  /// Opens the WebUntis lesson sync for this group; `null` when the library
  /// has no WebUntis connection or the group is archived.
  final VoidCallback? onSyncWebUntis;
  final ValueChanged<SessionSummary>? onEditSession;
  final ValueChanged<SessionSummary>? onDeleteSession;
  final void Function(SessionSummary summary, bool cancelled)? onSetCancelled;

  /// Day and first period of the group's cancelled lessons.
  final Set<(DateTime, int)> cancelled;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: appCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'sessions_overview'.tr(),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (onSyncWebUntis != null) ...[
                  Tooltip(
                    message: 'webuntis_sync_lessons'.tr(),
                    child: OutlinedButton.icon(
                      onPressed: onSyncWebUntis,
                      icon: const Icon(Icons.cloud_sync_outlined),
                      label: Text('webuntis'.tr()),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                ],
                if (onAddSession != null)
                  FilledButton.tonal(
                    onPressed: onAddSession,
                    child: Text('plan_session'.tr()),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            sessionSummariesValue.when(
              data: (summaries) => summaries.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.large,
                        ),
                        child: Text(
                          'no_sessions'.tr(),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ),
                    )
                  : _SessionsTable(
                      groupId: groupId,
                      summaries: summaries,
                      categories: categories,
                      gradeScaleEntries: gradeScaleEntries,
                      onEdit: onEditSession,
                      onDelete: onDeleteSession,
                      onSetCancelled: onSetCancelled,
                      cancelled: cancelled,
                    ),
              error: (error, stackTrace) =>
                  AppErrorText(error: error, stackTrace: stackTrace),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionsTable extends StatelessWidget {
  const _SessionsTable({
    required this.groupId,
    required this.summaries,
    required this.categories,
    required this.gradeScaleEntries,
    required this.onEdit,
    required this.onDelete,
    required this.onSetCancelled,
    required this.cancelled,
  });

  final int groupId;
  final List<SessionSummary> summaries;
  final List<GradeCategory> categories;
  final List<GradeScaleEntry> gradeScaleEntries;
  final ValueChanged<SessionSummary>? onEdit;
  final ValueChanged<SessionSummary>? onDelete;
  final void Function(SessionSummary summary, bool cancelled)? onSetCancelled;
  final Set<(DateTime, int)> cancelled;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _SessionsTableHeader(),
        const Divider(height: 1),
        for (var i = 0; i < summaries.length; i++) ...[
          _buildRow(context, summaries[i]),
          if (i < summaries.length - 1) const Divider(height: 1),
        ],
      ],
    );
  }

  Widget _buildRow(BuildContext context, SessionSummary summary) {
    final session = summary.session;
    final locale = context.locale.toLanguageTag();
    final periods = formatPeriodRange(session.periodStart, session.periodEnd);
    final isCancelled =
        cancelled.contains((session.date, session.periodStart)) ||
        cancelled.contains((session.date, 0));
    final mutedStyle = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    // Nobody could attend a cancelled lesson, so it has no share to show.
    double? share(double? value) => isCancelled ? null : value;

    return InkWell(
      onTap: () => context.push(
        _lessonModeLocation(
          groupId: groupId,
          date: session.date,
          categoryId: session.categoryId,
          periods: session.periodStart > 0
              ? (start: session.periodStart, end: session.periodEnd)
              : null,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
        child: Row(
          children: [
            _SessionsTableCell(
              flex: 2,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.yMMMd(locale).format(session.date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: isCancelled
                        ? mutedStyle.copyWith(
                            decoration: TextDecoration.lineThrough,
                          )
                        : null,
                  ),
                  if (periods.isNotEmpty)
                    Text(
                      'periods_short'.tr(namedArgs: {'periods': periods}),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            _SessionsTableCell(
              flex: 3,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isCancelled)
                    Row(
                      children: [
                        Icon(
                          Icons.event_busy_outlined,
                          size: 14,
                          color: mutedStyle.color,
                        ),
                        const SizedBox(width: AppSpacing.xSmall),
                        Flexible(
                          child: Text(
                            'lesson_cancelled'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: mutedStyle,
                          ),
                        ),
                      ],
                    ),
                  if (session.label.isNotEmpty)
                    Text(
                      session.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: isCancelled ? mutedStyle : null,
                    )
                  else if (!isCancelled)
                    Text(
                      'no_label'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  if (session.description != null &&
                      session.description!.isNotEmpty)
                    Text(
                      session.description!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            _SessionsTableCell(
              flex: 2,
              child: Text(
                session.categoryName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _SessionsTableCell(
              flex: 1,
              child: _PercentCell(value: share(summary.attendancePercent)),
            ),
            _SessionsTableCell(
              flex: 1,
              child: _PercentCell(value: share(summary.homeworkPercent)),
            ),
            _SessionsTableCell(
              flex: 1,
              child: _PercentCell(value: share(summary.materialPercent)),
            ),
            _SessionsTableCell(
              flex: 1,
              child: summary.gradeMean != null
                  ? Text(
                      formatNumber(summary.gradeMean!),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : const Text('–', textAlign: TextAlign.center),
            ),
            SizedBox(
              width: 40,
              child: _SessionRowActions(
                summary: summary,
                onEdit: onEdit,
                onDelete: onDelete,
                cancelled: isCancelled,
                onSetCancelled: onSetCancelled,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header row for [_SessionsTable]. A plain [Row] of [Expanded] cells
/// instead of [DataTable] so it never needs to scroll horizontally: cells
/// share the available width and truncate with an ellipsis rather than
/// wrapping or forcing the table wider than its container.
class _SessionsTableHeader extends StatelessWidget {
  const _SessionsTableHeader();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.w700);
    Widget cell(String key, int flex, {TextAlign align = TextAlign.center}) {
      return _SessionsTableCell(
        flex: flex,
        child: Text(
          key.tr(),
          style: style,
          textAlign: align,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      child: Row(
        children: [
          cell('date', 2, align: TextAlign.start),
          cell('session_label', 3, align: TextAlign.start),
          cell('grade_category', 2, align: TextAlign.start),
          cell('attendance', 1),
          cell('homework', 1),
          cell('material', 1),
          cell('grade', 1),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}

class _SessionsTableCell extends StatelessWidget {
  const _SessionsTableCell({required this.flex, required this.child});

  final int flex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: child,
      ),
    );
  }
}

class _PercentCell extends StatelessWidget {
  const _PercentCell({required this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    if (value == null) return const Text('–');
    return Text('${value!.toStringAsFixed(0)} %');
  }
}

class _SessionRowActions extends StatelessWidget {
  const _SessionRowActions({
    required this.summary,
    required this.onEdit,
    required this.onDelete,
    required this.cancelled,
    required this.onSetCancelled,
  });

  final SessionSummary summary;
  final ValueChanged<SessionSummary>? onEdit;
  final ValueChanged<SessionSummary>? onDelete;
  final bool cancelled;
  final void Function(SessionSummary summary, bool cancelled)? onSetCancelled;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_SessionAction>(
      onSelected: (action) {
        switch (action) {
          case _SessionAction.edit:
            onEdit?.call(summary);
          case _SessionAction.toggleCancelled:
            onSetCancelled?.call(summary, !cancelled);
          case _SessionAction.delete:
            onDelete?.call(summary);
        }
      },
      itemBuilder: (_) => [
        if (onEdit != null)
          PopupMenuItem(
            value: _SessionAction.edit,
            child: Text('edit_session'.tr()),
          ),
        if (onSetCancelled != null)
          PopupMenuItem(
            value: _SessionAction.toggleCancelled,
            child: Text(
              (cancelled ? 'lesson_takes_place' : 'mark_lesson_cancelled').tr(),
            ),
          ),
        if (onDelete != null)
          PopupMenuItem(
            value: _SessionAction.delete,
            child: Text('delete_session'.tr()),
          ),
      ],
    );
  }
}

enum _SessionAction { edit, toggleCancelled, delete }
