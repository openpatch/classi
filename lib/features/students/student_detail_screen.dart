import 'dart:developer' as developer;
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import 'package:go_router/go_router.dart';

import '../attachments/attachment_providers.dart';
import '../attachments/data/attachment_repository.dart';
import '../attachments/ui/attachment_list.dart';
import '../exams/exam_providers.dart';
import '../exams/ui/exam_actions.dart' show examLocation;
import '../exams/ui/student_exam_results_card.dart';
import '../../shared/widgets/adaptive_layout.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../features/attendance/attendance_state.dart';
import '../../features/attendance/attendance_statistics.dart';
import '../../features/attendance/group_attendance_card.dart';
import '../../features/grades/grade_editor_sheet.dart';
import '../../features/groups/group_detail_screen.dart';
import '../../features/homework/homework_log_editor.dart';
import '../../features/material_tracking/material_log_editor.dart';
import '../../features/notes/note_editor.dart';
import '../../features/notes/note_links.dart';
import '../../features/students/student_form.dart';
import '../../shared/utils/grade_categories.dart';
import '../../shared/utils/formatting.dart';
import '../../shared/theme/app_ui.dart';
import '../../shared/widgets/app_bar_title.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/content_constraints.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/student_avatar.dart';
import '../../shared/widgets/swipe_action_background.dart';

final studentProvider = StreamProvider.autoDispose.family<Student?, int>(
  (ref, studentId) =>
      ref.watch(studentRepositoryProvider).watchStudent(studentId),
);

final studentGradesProvider = StreamProvider.autoDispose
    .family<List<GradeEntry>, int>(
      (ref, studentId) =>
          ref.watch(gradeRepositoryProvider).watchStudentGrades(studentId),
    );

final studentMaterialProvider = StreamProvider.autoDispose
    .family<List<MaterialLog>, int>(
      (ref, studentId) =>
          ref.watch(materialRepositoryProvider).watchStudentLogs(studentId),
    );

final studentHomeworkProvider = StreamProvider.autoDispose
    .family<List<HomeworkLog>, int>(
      (ref, studentId) =>
          ref.watch(homeworkRepositoryProvider).watchStudentLogs(studentId),
    );

final studentNotesProvider = StreamProvider.autoDispose
    .family<List<TeacherNote>, int>(
      (ref, studentId) =>
          ref.watch(noteRepositoryProvider).watchNotesForStudent(studentId),
    );

final studentListItemsProvider = StreamProvider.autoDispose
    .family<List<({Checklist list, ChecklistItem item})>, int>(
      (ref, studentId) =>
          ref.watch(listRepositoryProvider).watchItemsForStudent(studentId),
    );

final studentAttendanceProvider = StreamProvider.autoDispose
    .family<List<AttendanceLog>, int>(
      (ref, studentId) =>
          ref.watch(attendanceRepositoryProvider).watchStudentLogs(studentId),
    );

final availableGroupsProvider = FutureProvider.autoDispose<List<Group>>(
  (ref) => ref
      .watch(groupRepositoryProvider)
      .allActiveGroups(schoolYearId: ref.watch(activeSchoolYearIdProvider)),
);

final availableStudentsProvider = StreamProvider.autoDispose<List<Student>>(
  (ref) => ref
      .watch(studentRepositoryProvider)
      .watchAllStudents(sortField: ref.watch(studentSortFieldProvider)),
);

/// Date range filter applied across all student-detail tabs.
@immutable
class DateRangeFilter {
  const DateRangeFilter._({
    this.start,
    this.end,
    this._preset,
    this.timeframeId,
  });

  /// No filter — show all data.
  const DateRangeFilter.all()
    : start = null,
      end = null,
      _preset = null,
      timeframeId = null;

  /// One of the built-in quick filters.
  factory DateRangeFilter.fromPreset(QuickFilter preset) {
    final now = DateTime.now();
    final start = switch (preset) {
      QuickFilter.oneMonth => DateTime(now.year, now.month - 1, now.day),
      QuickFilter.threeMonths => DateTime(now.year, now.month - 3, now.day),
      QuickFilter.sixMonths => DateTime(now.year, now.month - 6, now.day),
      QuickFilter.thisYear => DateTime(now.year),
    };
    return DateRangeFilter._(start: start, preset: preset);
  }

  /// Explicit custom range chosen by the user via a date-range picker.
  factory DateRangeFilter.custom({
    required DateTime start,
    required DateTime end,
  }) => DateRangeFilter._(start: start, end: end);

  /// Filter based on a timeframe's date range.
  factory DateRangeFilter.fromTimeframe(Timeframe timeframe) {
    return DateRangeFilter._(
      start: timeframe.startDate,
      end: timeframe.endDate,
      timeframeId: timeframe.id,
    );
  }

  final DateTime? start;

  /// Exclusive upper bound — `null` means "up to now".
  final DateTime? end;

  final QuickFilter? _preset;

  /// The timeframe ID if this filter was created from a timeframe.
  final int? timeframeId;

  bool get isAll => start == null && end == null;
  bool get isCustom => _preset == null && !isAll && timeframeId == null;
  bool get isTimeframe => timeframeId != null;
  QuickFilter? get activePreset => _preset;

  bool includes(DateTime date) {
    final d = DateUtils.dateOnly(date);
    if (start != null && d.isBefore(DateUtils.dateOnly(start!))) return false;
    if (end != null && d.isAfter(DateUtils.dateOnly(end!))) return false;
    return true;
  }

  /// Human-readable label for the active filter.
  String label(BuildContext context) {
    if (isAll) return 'filter_all'.tr();
    if (isTimeframe) return 'timeframe'.tr();
    if (_preset != null) {
      return switch (_preset) {
        QuickFilter.oneMonth => 'filter_1_month'.tr(),
        QuickFilter.threeMonths => 'filter_3_months'.tr(),
        QuickFilter.sixMonths => 'filter_6_months'.tr(),
        QuickFilter.thisYear => 'filter_this_year'.tr(),
      };
    }
    // Custom range
    final fmt = DateFormat.yMd(context.locale.toLanguageTag());
    final from = start != null ? fmt.format(start!) : '…';
    final to = end != null ? fmt.format(end!) : 'now'.tr();
    return '$from – $to';
  }
}

enum QuickFilter { oneMonth, threeMonths, sixMonths, thisYear }

final studentDateFilterProvider = StateProvider.autoDispose
    .family<DateRangeFilter, int>((ref, _) => const DateRangeFilter.all());

class StudentDetailScreen extends ConsumerWidget {
  const StudentDetailScreen({required this.studentId, super.key});

  final int studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortField = ref.watch(studentSortFieldProvider);
    final studentValue = ref.watch(studentProvider(studentId));

    return studentValue.when(
      data: (student) {
        if (student == null) {
          return const Scaffold(body: SizedBox.shrink());
        }

        final groupValue = ref.watch(groupProvider(student.groupId));
        final gradesValue = ref.watch(studentGradesProvider(studentId));
        final materialValue = ref.watch(studentMaterialProvider(studentId));
        final homeworkValue = ref.watch(studentHomeworkProvider(studentId));
        final notesValue = ref.watch(studentNotesProvider(studentId));
        final listItemsValue = ref.watch(studentListItemsProvider(studentId));
        final attendanceValue = ref.watch(studentAttendanceProvider(studentId));
        final groupsValue = ref.watch(availableGroupsProvider);
        final allStudentsValue = ref.watch(availableStudentsProvider);
        final group = groupValue.value;
        final groupColor = group == null ? null : colorFromHex(group.colorHex);
        final groupForeground = groupColor == null
            ? null
            : onColorForBackground(groupColor);
        // Counted against the group's lessons, like the group's attendance
        // card, so both show the same rate.
        final groupAttendance =
            ref.watch(groupAttendanceProvider(student.groupId)).value ??
            const <AttendanceLog>[];
        final attendanceRate = studentAttendanceStats(
          studentId: student.id,
          groupLogs: groupAttendance,
        ).attendanceRate;
        final attendancePercent = attendanceRate == null
            ? null
            : (attendanceRate * 100).round();
        final attendanceSubtitle = attendancePercent != null
            ? '$attendancePercent% ${'present'.tr()}'
            : null;
        final groupAveragesMap = ref
            .watch(groupAveragesProvider(student.groupId))
            .value;
        final classAverage =
            groupAveragesMap != null && groupAveragesMap.isNotEmpty
            ? groupAveragesMap.values.reduce((a, b) => a + b) /
                  groupAveragesMap.length
            : null;
        final appBarSubtitle = [
          group?.name,
          attendanceSubtitle,
        ].nonNulls.join(' · ');

        final dateFilter = ref.watch(studentDateFilterProvider(studentId));

        final filteredGradesValue = gradesValue.whenData(
          (list) => list.where((g) => dateFilter.includes(g.date)).toList(),
        );
        final filteredMaterialValue = materialValue.whenData(
          (list) => list.where((m) => dateFilter.includes(m.date)).toList(),
        );
        final filteredHomeworkValue = homeworkValue.whenData(
          (list) => list.where((h) => dateFilter.includes(h.date)).toList(),
        );
        final filteredAttendanceValue = attendanceValue.whenData(
          (list) => list.where((a) => dateFilter.includes(a.date)).toList(),
        );
        final filteredNotesValue = notesValue.whenData(
          (list) =>
              list.where((n) => dateFilter.includes(n.createdAt)).toList(),
        );

        return DefaultTabController(
          length: 7,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: groupColor,
              foregroundColor: groupForeground,
              leading: BackButton(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                    return;
                  }
                  context.go('/groups/${student.groupId}');
                },
              ),
              title: Row(
                children: [
                  StudentAvatar(student: student, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppBarTitle(
                      title: studentDisplayNameWithOrigin(
                        firstName: student.firstName,
                        lastName: student.lastName,
                        callName: student.callName,
                        originNote: student.originNote,
                        sortField: sortField,
                      ),
                      subtitle: appBarSubtitle.isEmpty ? null : appBarSubtitle,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  onPressed: () =>
                      context.push('/students/${student.id}/summary'),
                  icon: const Icon(Icons.summarize_outlined),
                  tooltip: 'parent_summary'.tr(),
                ),
                IconButton(
                  onPressed: () => _editStudent(context, ref, student),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'edit'.tr(),
                ),
              ],
              bottom: AdaptiveTabBar(
                alwaysScrollable: true,
                foregroundColor: groupForeground,
                tabs: [
                  Tab(text: 'attendance'.tr()),
                  Tab(text: 'grades'.tr()),
                  Tab(text: 'material'.tr()),
                  Tab(text: 'homework'.tr()),
                  Tab(text: 'notes'.tr()),
                  Tab(text: 'lists'.tr()),
                  Tab(text: 'attachments'.tr()),
                ],
              ),
            ),
            body: Column(
              children: [
                ContentConstraints(
                  maxWidth: kDataContentMaxWidth,
                  child: _DateFilterChips(studentId: studentId),
                ),
                Expanded(
                  child: ContentConstraints(
                    maxWidth: kDataContentMaxWidth,
                    child: TabBarView(
                      children: [
                        _AttendanceTab(
                          studentId: student.id,
                          attendanceValue: filteredAttendanceValue,
                          stats: studentAttendanceStats(
                            studentId: student.id,
                            groupLogs: groupAttendance.where(
                              (log) => dateFilter.includes(log.date),
                            ),
                          ),
                        ),
                        _GradesTab(
                          studentId: student.id,
                          gradesValue: filteredGradesValue,
                          gradeScaleJson: groupValue.value?.gradeScaleJson,
                          gradeCategoriesJson:
                              groupValue.value?.gradeCategoriesJson,
                          groupId: groupValue.value?.id,
                          classAverage: classAverage,
                        ),
                        _MaterialTab(
                          studentId: student.id,
                          materialValue: filteredMaterialValue,
                        ),
                        _HomeworkTab(
                          studentId: student.id,
                          homeworkValue: filteredHomeworkValue,
                        ),
                        _StudentNotesTab(
                          studentId: student.id,
                          notesValue: filteredNotesValue,
                          groups: groupsValue.value ?? const [],
                          students: allStudentsValue.value ?? const [],
                        ),
                        _ListsTab(
                          studentId: student.id,
                          listItemsValue: listItemsValue,
                        ),
                        ListView(
                          padding: screenPadding(context),
                          children: [
                            AttachmentList(
                              scope: StudentAttachments(student.id),
                              readOnly: group?.archivedAt != null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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

  Future<void> _editStudent(
    BuildContext context,
    WidgetRef ref,
    Student student,
  ) async {
    var deleted = false;
    final result = await showStudentFormSheet(
      context: context,
      initialFirstName: student.firstName,
      initialLastName: student.lastName,
      initialCallName: student.callName,
      initialOriginNote: student.originNote,
      initialAvatarJson: student.avatarJson,
      title: 'edit'.tr(),
      onDelete: () async {
        try {
          await ref.read(studentRepositoryProvider).deleteStudent(student.id);
          await ref.read(documentGarbageCollectorProvider)();
          deleted = true;
        } catch (e, st) {
          developer.log(
            'Failed to delete student',
            name: 'classi.student_detail',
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
      },
    );
    if (deleted) {
      if (!context.mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/groups/${student.groupId}');
      }
      return;
    }
    if (result == null) {
      return;
    }

    try {
      await ref
          .read(studentRepositoryProvider)
          .updateStudent(
            id: student.id,
            firstName: result.firstName,
            lastName: result.lastName,
            callName: result.callName,
            originNote: result.originNote,
            avatarJson: result.avatarJson,
          );
    } catch (e, st) {
      developer.log(
        'Failed to update student',
        name: 'classi.student_detail',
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
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return SwipeActionBackground(
      alignment: Alignment.centerRight,
      icon: Icons.delete_outline,
      label: 'delete'.tr(),
      backgroundColor: Theme.of(context).colorScheme.errorContainer,
      foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
    );
  }
}

class _DateFilterChips extends ConsumerWidget {
  const _DateFilterChips({required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(studentDateFilterProvider(studentId));
    final notifier = ref.read(studentDateFilterProvider(studentId).notifier);
    final timeframesValue = ref.watch(studentTimeframesProvider(studentId));

    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: screenPadding(context).left,
          vertical: AppSpacing.small,
        ),
        children: [
          // All
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text('filter_all'.tr()),
              selected: current.isAll,
              onSelected: (_) => notifier.state = const DateRangeFilter.all(),
            ),
          ),
          // Quick presets
          for (final preset in QuickFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(DateRangeFilter.fromPreset(preset).label(context)),
                selected: current.activePreset == preset,
                onSelected: (_) =>
                    notifier.state = DateRangeFilter.fromPreset(preset),
              ),
            ),
          // Timeframes
          ...timeframesValue.when(
            data: (timeframes) => [
              for (final timeframe in timeframes)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(timeframe.label),
                    selected: current.timeframeId == timeframe.id,
                    onSelected: (_) => notifier.state =
                        DateRangeFilter.fromTimeframe(timeframe),
                    tooltip:
                        '${formatShortDate(timeframe.startDate)} – ${formatShortDate(timeframe.endDate)}',
                  ),
                ),
            ],
            loading: () => [
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            ],
            error: (_, _) => <Widget>[],
          ),
          // Custom range
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: current.isCustom
                ? FilterChip(
                    label: Text(current.label(context)),
                    selected: true,
                    onSelected: (_) => _pickCustomRange(context, ref, current),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () =>
                        notifier.state = const DateRangeFilter.all(),
                  )
                : ActionChip(
                    avatar: const Icon(Icons.calendar_month_outlined, size: 18),
                    label: Text('filter_custom'.tr()),
                    onPressed: () => _pickCustomRange(context, ref, current),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCustomRange(
    BuildContext context,
    WidgetRef ref,
    DateRangeFilter current,
  ) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1),
      initialDateRange: current.start != null
          ? DateTimeRange(start: current.start!, end: current.end ?? now)
          : null,
    );
    if (picked == null) return;
    ref.read(studentDateFilterProvider(studentId).notifier).state =
        DateRangeFilter.custom(start: picked.start, end: picked.end);
  }
}

class _GradesTab extends ConsumerStatefulWidget {
  const _GradesTab({
    required this.studentId,
    required this.gradesValue,
    required this.gradeScaleJson,
    required this.gradeCategoriesJson,
    this.groupId,
    this.classAverage,
  });

  final int studentId;
  final int? groupId;
  final AsyncValue<List<GradeEntry>> gradesValue;
  final String? gradeScaleJson;
  final String? gradeCategoriesJson;
  final double? classAverage;

  @override
  ConsumerState<_GradesTab> createState() => _GradesTabState();
}

class _GradesTabState extends ConsumerState<_GradesTab> {
  final Set<String> _selectedCategoryIds = <String>{};
  Set<String> _knownCategoryIds = const <String>{};
  bool _initializedCategorySelection = false;

  @override
  Widget build(BuildContext context) {
    final dateFilter = ref.watch(studentDateFilterProvider(widget.studentId));
    final timeframesValue = ref.watch(
      studentTimeframesProvider(widget.studentId),
    );
    final timeframeGradesValue = ref.watch(
      studentTimeframeGradesProvider(widget.studentId),
    );

    return widget.gradesValue.when(
      data: (grades) {
        final gradeScaleEntries = widget.gradeScaleJson == null
            ? defaultGradeScaleEntries
            : parseGradeScaleEntries(widget.gradeScaleJson!);
        final gradeScale = [for (final entry in gradeScaleEntries) entry.label];
        final gradeCategories = parseGradeCategories(
          widget.gradeCategoriesJson,
        );
        _syncCategorySelection(gradeCategories);

        final filteredGrades = [
          for (final grade in grades)
            if (_selectedCategoryIds.contains(grade.categoryId)) grade,
        ];
        final tableGrades = [...filteredGrades]
          ..sort((left, right) => right.date.compareTo(left.date));
        final chartGrades = [...filteredGrades]
          ..sort((left, right) => left.date.compareTo(right.date));

        // Join timeframes with timeframe grades and filter based on date filter
        final timeframeGrades = timeframeGradesValue.when(
          data: (tfGrades) => tfGrades,
          loading: () => const [],
          error: (_, _) => const [],
        );
        final timeframes = timeframesValue.when(
          data: (tfs) => tfs,
          loading: () => const [],
          error: (_, _) => const [],
        );

        final timeframeMap = {for (final t in timeframes) t.id: t};
        final joinedGrades = timeframeGrades
            .where((g) => timeframeMap.containsKey(g.timeframeId))
            .map(
              (g) => (timeframe: timeframeMap[g.timeframeId]!, grade: g.grade),
            )
            .toList();

        final filteredTimeframeGrades = dateFilter.isAll
            ? joinedGrades
            : joinedGrades.where((tg) {
                final tf = tg.timeframe;
                if (dateFilter.isTimeframe) {
                  return tf.id == dateFilter.timeframeId;
                }
                final filterStart = dateFilter.start ?? DateTime(2000);
                final filterEnd = dateFilter.end ?? DateTime.now();
                return !(tf.endDate.isBefore(filterStart) ||
                    tf.startDate.isAfter(filterEnd));
              }).toList();

        // Add timeframe grades to chart data
        final numericGrades = <({GradeEntry grade, double value})>[];
        for (final grade in chartGrades) {
          final parsed = gradeValueToNumber(grade.value, gradeScaleEntries);
          if (parsed != null) {
            numericGrades.add((grade: grade, value: parsed));
          }
        }

        // Add timeframe grades as chart data points
        // Use the end date of the timeframe and a special category
        for (final tg in filteredTimeframeGrades) {
          final parsed = gradeValueToNumber(tg.grade, gradeScaleEntries);
          if (parsed != null) {
            // Create a synthetic GradeEntry for the timeframe grade
            // Use the timeframe's end date as the grade date
            final syntheticGrade = GradeEntriesTableData(
              id: -tg.timeframe.id, // Use negative ID to avoid conflicts
              studentId: widget.studentId,
              date: tg.timeframe.endDate,
              sessionLabel: 'Timeframe: ${tg.timeframe.label}',
              value: tg.grade,
              categoryId: 'timeframe-final',
              categoryName: 'Timeframe Final',
              createdAt: tg.timeframe.endDate,
              updatedAt: tg.timeframe.endDate,
            );
            numericGrades.add((grade: syntheticGrade, value: parsed));
          }
        }

        // Sort all grades by date for the chart
        numericGrades.sort((a, b) => a.grade.date.compareTo(b.grade.date));
        final categorySums = <String, double>{};
        final categoryCounts = <String, int>{};
        for (final entry in numericGrades) {
          categorySums[entry.grade.categoryId] =
              (categorySums[entry.grade.categoryId] ?? 0) + entry.value;
          categoryCounts[entry.grade.categoryId] =
              (categoryCounts[entry.grade.categoryId] ?? 0) + 1;
        }
        final categoryAverages = <({double value, String categoryId})>[];
        for (final entry in categorySums.entries) {
          final categoryId = entry.key;
          final average = entry.value / categoryCounts[categoryId]!;
          categoryAverages.add((value: average, categoryId: categoryId));
        }
        final average = calculateWeightedAverage(
          categoryAverages,
          gradeCategories,
        );

        return ListView(
          padding: screenPadding(context),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () =>
                    _addGrade(context, gradeScale, gradeCategories),
                icon: const Icon(Icons.add),
                label: Text('add_grade'.tr()),
              ),
            ),
            const SizedBox(height: 12),
            if (gradeCategories.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in gradeCategories)
                    FilterChip(
                      selected: _selectedCategoryIds.contains(category.id),
                      onSelected: (_) => setState(() {
                        if (!_selectedCategoryIds.remove(category.id)) {
                          _selectedCategoryIds.add(category.id);
                        }
                      }),
                      avatar: CircleAvatar(
                        radius: 7,
                        backgroundColor: colorForCategory(category),
                      ),
                      label: Text(category.name),
                      selectedColor: colorForCategory(category)
                          .withValues(alpha: 0.18),
                    ),
                ],
              ),
            if (gradeCategories.isNotEmpty) const SizedBox(height: 12),
            if (numericGrades.isNotEmpty && average != null)
              _GradeChartCard(
                numericGrades: numericGrades,
                average: average,
                classAverage: widget.classAverage,
                gradeScaleEntries: gradeScaleEntries,
                categories: gradeCategories,
              ),
            if (numericGrades.isNotEmpty && average != null)
              const SizedBox(height: 16),
            if (widget.groupId != null)
              StudentExamResultsCard(
                groupId: widget.groupId!,
                studentId: widget.studentId,
              ),
            // Timeframe grades section (displayed above grades table)
            if (filteredTimeframeGrades.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'timeframe_grades'.tr(),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ...filteredTimeframeGrades.map(
                        (tg) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(tg.timeframe.label),
                          subtitle: Text(
                            '${formatShortDate(tg.timeframe.startDate)} – ${formatShortDate(tg.timeframe.endDate)}',
                          ),
                          trailing: Text(
                            tg.grade,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          onTap: () =>
                              context.push('/groups/${tg.timeframe.groupId}'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (grades.isEmpty && filteredTimeframeGrades.isEmpty)
              EmptyState(icon: Icons.show_chart, title: 'empty_grades'.tr())
            else if (filteredGrades.isEmpty && filteredTimeframeGrades.isEmpty)
              EmptyState(
                icon: Icons.filter_alt_off_outlined,
                title: 'empty_filtered_grades'.tr(),
              )
            else
              _GradesTable(
                grades: tableGrades,
                categories: gradeCategories,
                onEdit: (grade) =>
                    _editGrade(context, grade, gradeScale, gradeCategories),
                onAction: (action, grade) => _handleGradeAction(
                  context,
                  action,
                  grade,
                  gradeScale,
                  gradeCategories,
                ),
              ),
          ],
        );
      },
      error: (error, stackTrace) =>
          AppErrorState(error: error, stackTrace: stackTrace),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  int? get _gradesPerRow {
    final gradeScaleEntries = widget.gradeScaleJson == null
        ? defaultGradeScaleEntries
        : parseGradeScaleEntries(widget.gradeScaleJson!);
    return ref
        .read(gradeSystemControllerProvider)
        .gradesPerRowFor(gradeScaleEntries);
  }

  void _syncCategorySelection(List<GradeCategory> categories) {
    final categoryIds = {for (final category in categories) category.id};
    if (!_initializedCategorySelection) {
      _selectedCategoryIds
        ..clear()
        ..addAll(categoryIds);
      _knownCategoryIds = categoryIds;
      _initializedCategorySelection = true;
      return;
    }

    _selectedCategoryIds.removeWhere((id) => !categoryIds.contains(id));
    final newIds = categoryIds.difference(_knownCategoryIds);
    _selectedCategoryIds.addAll(newIds);
    _knownCategoryIds = categoryIds;
  }

  Future<void> _editGrade(
    BuildContext context,
    GradeEntry grade,
    List<String> gradeScale,
    List<GradeCategory> gradeCategories,
  ) async {
    // A grade computed by an exam is changed through the exam's points.
    if (grade.examId != null) {
      await _openExam(context, grade.examId!);
      return;
    }
    final result = await showGradeEditorSheet(
      context: context,
      gradeScale: gradeScale,
      gradeCategories: gradeCategories,
      gradesPerRow: _gradesPerRow,
      initialDate: grade.date,
      initialSessionLabel: grade.sessionLabel,
      initialValue: grade.value,
      initialCategoryId: grade.categoryId,
      title: 'edit_grade'.tr(),
    );
    if (result == null) {
      return;
    }

    await ref
        .read(gradeRepositoryProvider)
        .updateEntry(
          id: grade.id,
          studentId: grade.studentId,
          date: result.date,
          sessionLabel: result.sessionLabel,
          value: result.value,
          categoryId: result.categoryId,
          categoryName: result.categoryName,
        );
  }

  Future<void> _openExam(BuildContext context, int examId) async {
    final exam = await ref.read(examRepositoryProvider).getExam(examId);
    if (exam == null || !context.mounted) return;
    context.push(examLocation(exam.groupId, exam.id));
  }

  Future<void> _addGrade(
    BuildContext context,
    List<String> gradeScale,
    List<GradeCategory> gradeCategories,
  ) async {
    final result = await showGradeEditorSheet(
      context: context,
      gradeScale: gradeScale,
      gradeCategories: gradeCategories,
      gradesPerRow: _gradesPerRow,
      title: 'add_grade'.tr(),
    );
    if (result == null) {
      return;
    }

    await ref
        .read(gradeRepositoryProvider)
        .saveEntry(
          studentId: widget.studentId,
          date: result.date,
          sessionLabel: result.sessionLabel,
          value: result.value,
          categoryId: result.categoryId,
          categoryName: result.categoryName,
        );
  }

  Future<void> _handleGradeAction(
    BuildContext context,
    _GradeRowAction action,
    GradeEntry grade,
    List<String> gradeScale,
    List<GradeCategory> gradeCategories,
  ) async {
    switch (action) {
      case _GradeRowAction.edit:
        await _editGrade(context, grade, gradeScale, gradeCategories);
        return;
      case _GradeRowAction.delete:
        if (grade.examId != null) return;
        final confirmed = await showConfirmDialog(
          context: context,
          title: 'confirm_delete'.tr(namedArgs: {'name': grade.value}),
          body: _gradeLabelText(grade.sessionLabel),
        );
        if (confirmed) {
          await ref.read(gradeRepositoryProvider).deleteEntry(grade.id);
        }
        return;
    }
  }
}

class _GradesTable extends StatelessWidget {
  const _GradesTable({
    required this.grades,
    required this.categories,
    required this.onEdit,
    required this.onAction,
  });

  final List<GradeEntry> grades;
  final List<GradeCategory> categories;
  final ValueChanged<GradeEntry> onEdit;
  final void Function(_GradeRowAction action, GradeEntry grade) onAction;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMd(context.locale.toLanguageTag());

    return Card(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          return Column(
            children: [
              _GradeTableHeader(compact: compact),
              const Divider(height: 1),
              for (var index = 0; index < grades.length; index++) ...[
                _GradeTableRow(
                  compact: compact,
                  grade: grades[index],
                  categoryLabel: categoryNameFor(
                    categoryId: grades[index].categoryId,
                    categories: categories,
                    fallbackName: grades[index].categoryName,
                  ),
                  categoryColor: colorForCategoryId(
                    categoryId: grades[index].categoryId,
                    categories: categories,
                  ),
                  dateLabel: dateFormat.format(grades[index].date),
                  onTap: () => onEdit(grades[index]),
                  onAction: (action) => onAction(action, grades[index]),
                ),
                if (index != grades.length - 1) const Divider(height: 1),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Fits a medium date and the row's menu button.
const double _gradeDateColumnWidth = 152;

class _GradeTableHeader extends StatelessWidget {
  const _GradeTableHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              'grades'.tr(),
              style: Theme.of(context).textTheme.labelLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          if (!compact) ...[
            Expanded(
              flex: 2,
              child: Text(
                'grade_category'.tr(),
                style: Theme.of(context).textTheme.labelLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 3,
            child: Text(
              'label'.tr(),
              style: Theme.of(context).textTheme.labelLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: 12),
            SizedBox(
              width: _gradeDateColumnWidth,
              child: Text(
                'date'.tr(),
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GradeTableRow extends StatelessWidget {
  const _GradeTableRow({
    required this.compact,
    required this.grade,
    required this.categoryLabel,
    required this.categoryColor,
    required this.dateLabel,
    required this.onTap,
    required this.onAction,
  });

  /// Puts the category below the label instead of in its own column.
  final bool compact;
  final GradeEntry grade;
  final String categoryLabel;
  final Color categoryColor;
  final String dateLabel;
  final VoidCallback onTap;
  final ValueChanged<_GradeRowAction> onAction;

  @override
  Widget build(BuildContext context) {
    final badge = _GradeCategoryBadge(
      label: categoryLabel,
      color: categoryColor,
    );
    final label = Text(
      _gradeLabelText(grade.sessionLabel),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      grade.value,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  if (grade.examId != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Tooltip(
                        message: 'exam_grade_from_exam'.tr(),
                        child: const Icon(Icons.assignment_outlined, size: 14),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (compact)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    label,
                    const SizedBox(height: AppSpacing.xSmall),
                    Wrap(
                      spacing: AppSpacing.small,
                      runSpacing: AppSpacing.xSmall,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        badge,
                        Text(
                          dateLabel,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else ...[
              Expanded(
                flex: 2,
                child: Align(alignment: Alignment.centerLeft, child: badge),
              ),
              const SizedBox(width: 12),
              Expanded(flex: 3, child: label),
            ],
            const SizedBox(width: 12),
            SizedBox(
              width: compact ? null : _gradeDateColumnWidth,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (!compact)
                    Expanded(
                      child: Text(
                        dateLabel,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  PopupMenuButton<_GradeRowAction>(
                    onSelected: onAction,
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: _GradeRowAction.edit,
                        child: Text(
                          grade.examId == null ? 'edit'.tr() : 'exam_open'.tr(),
                        ),
                      ),
                      if (grade.examId == null)
                        PopupMenuItem(
                          value: _GradeRowAction.delete,
                          child: Text('delete'.tr()),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GradeChartCard extends StatelessWidget {
  const _GradeChartCard({
    required this.numericGrades,
    required this.average,
    required this.gradeScaleEntries,
    required this.categories,
    this.classAverage,
  });

  final List<({GradeEntry grade, double value})> numericGrades;
  final double average;
  final double? classAverage;
  final List<GradeScaleEntry> gradeScaleEntries;
  final List<GradeCategory> categories;

  @override
  Widget build(BuildContext context) {
    final rawValues = numericGrades
        .map((entry) => entry.value)
        .toList(growable: false);
    final minRaw = rawValues.reduce(math.min);
    final maxRaw = rawValues.reduce(math.max);
    final shouldInvert = gradeScaleLowerValuesAreBetter(gradeScaleEntries);
    final plottedValues = [
      for (final value in rawValues)
        shouldInvert ? _flipValue(minRaw, maxRaw, value) : value,
    ];
    final plottedAverage = shouldInvert
        ? _flipValue(minRaw, maxRaw, average)
        : average;
    final plottedClassAverage = classAverage != null
        ? (shouldInvert
              ? _flipValue(minRaw, maxRaw, classAverage!)
              : classAverage)
        : null;
    final minPlot = [
      ...plottedValues,
      plottedClassAverage,
    ].nonNulls.reduce(math.min);
    final maxPlot = [
      ...plottedValues,
      plottedClassAverage,
    ].nonNulls.reduce(math.max);
    final series = <_GradeSeries>[];
    final seenCategoryIds = <String>{};
    for (var index = 0; index < numericGrades.length; index++) {
      final categoryId = numericGrades[index].grade.categoryId;
      if (!seenCategoryIds.add(categoryId)) {
        continue;
      }

      final spots = <FlSpot>[];
      for (var spotIndex = 0; spotIndex < numericGrades.length; spotIndex++) {
        final grade = numericGrades[spotIndex].grade;
        if (grade.categoryId != categoryId) {
          continue;
        }
        spots.add(FlSpot(spotIndex.toDouble(), plottedValues[spotIndex]));
      }
      series.add(
        _GradeSeries(
          categoryId: categoryId,
          label: categoryNameFor(
            categoryId: categoryId,
            categories: categories,
            fallbackName: numericGrades[index].grade.categoryName,
          ),
          weight: weightForCategory(categoryId, categories),
          color: colorForCategoryId(
            categoryId: categoryId,
            categories: categories,
          ),
          spots: spots,
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('grades'.tr(), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text(
                    '${'average'.tr()}: '
                    '${gradeLabelForNumericValue(average, gradeScaleEntries)}',
                  ),
                ),
                if (classAverage != null)
                  Chip(
                    avatar: const CircleAvatar(
                      radius: 7,
                      backgroundColor: Colors.transparent,
                      child: Icon(Icons.people_outline, size: 12),
                    ),
                    label: Text(
                      '${'class_average'.tr()}: '
                      '${gradeLabelForNumericValue(classAverage!, gradeScaleEntries)}',
                    ),
                  ),
                Chip(label: Text('${numericGrades.length} ${'sessions'.tr()}')),
                for (final item in series)
                  Chip(
                    avatar: CircleAvatar(
                      radius: 7,
                      backgroundColor: item.color,
                    ),
                    label: Text('${item.label} (${formatNumber(item.weight)})'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 260,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: math.max(1, numericGrades.length - 1).toDouble(),
                  minY: minPlot - 0.4,
                  maxY: maxPlot + 0.4,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    verticalInterval: 1,
                    horizontalInterval: math.max(
                      1,
                      ((maxPlot - minPlot).abs() / 4).ceilToDouble(),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(),
                    topTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        // The padded ends would repeat the outermost grade.
                        minIncluded: false,
                        maxIncluded: false,
                        getTitlesWidget: (value, meta) {
                          final restored = shouldInvert
                              ? _flipValue(minRaw, maxRaw, value)
                              : value;
                          return Text(
                            gradeLabelForNumericValue(
                              restored,
                              gradeScaleEntries,
                            ),
                            style: Theme.of(context).textTheme.labelSmall,
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        // One step per grade; anything finer repeats dates.
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.round();
                          if (index < 0 || index >= numericGrades.length) {
                            return const SizedBox.shrink();
                          }

                          final interval = math.max(
                            1,
                            (numericGrades.length / 4).ceil(),
                          );
                          final shouldShow =
                              index == 0 ||
                              index == numericGrades.length - 1 ||
                              index % interval == 0;
                          if (!shouldShow) {
                            return const SizedBox.shrink();
                          }

                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat.Md(context.locale.toLanguageTag())
                                  .format(numericGrades[index].grade.date),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: plottedAverage,
                        dashArray: const [8, 4],
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      if (plottedClassAverage != null)
                        HorizontalLine(
                          y: plottedClassAverage,
                          dashArray: const [4, 4],
                          color: Theme.of(context).colorScheme.primary
                              .withValues(alpha: 0.6),
                          strokeWidth: 1.5,
                        ),
                    ],
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots
                            .map((spot) {
                              final grade = numericGrades[spot.x.round()].grade;
                              final category = series[spot.barIndex];
                              return LineTooltipItem(
                                '${category.label}: ${grade.value}\n'
                                '${_gradeLabelText(grade.sessionLabel)}\n'
                                '${DateFormat.yMMMd(context.locale.toLanguageTag()).format(grade.date)}',
                                TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onInverseSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              );
                            })
                            .toList(growable: false);
                      },
                    ),
                  ),
                  lineBarsData: [
                    for (final item in series)
                      LineChartBarData(
                        isCurved: true,
                        barWidth: 3,
                        color: item.color,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, bar, index) =>
                              FlDotCirclePainter(
                                radius: 4,
                                color: item.color,
                                strokeWidth: 1.5,
                                strokeColor: Theme.of(context)
                                    .colorScheme
                                    .surface,
                              ),
                        ),
                        spots: item.spots,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _flipValue(double minValue, double maxValue, double input) {
    return maxValue + minValue - input;
  }
}

class _GradeSeries {
  const _GradeSeries({
    required this.categoryId,
    required this.label,
    required this.weight,
    required this.color,
    required this.spots,
  });

  final String categoryId;
  final String label;
  final double weight;
  final Color color;
  final List<FlSpot> spots;
}

String _gradeLabelText(String sessionLabel) {
  final trimmed = sessionLabel.trim();
  return trimmed.isEmpty ? '—' : trimmed;
}

enum _GradeRowAction { edit, delete }

class _GradeCategoryBadge extends StatelessWidget {
  const _GradeCategoryBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _MaterialTab extends ConsumerWidget {
  const _MaterialTab({required this.studentId, required this.materialValue});

  final int studentId;
  final AsyncValue<List<MaterialLog>> materialValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return materialValue.when(
      data: (logs) {
        final hadMaterialCount = logs.where((log) => log.hadMaterial).length;
        final percentage = logs.isEmpty
            ? 0
            : ((hadMaterialCount / logs.length) * 100).round();

        return ListView(
          padding: screenPadding(context),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'material_summary'.tr(
                        namedArgs: {
                          'count': hadMaterialCount.toString(),
                          'total': logs.length.toString(),
                          'percent': percentage.toString(),
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => ref
                              .read(materialRepositoryProvider)
                              .saveLog(
                                studentId: studentId,
                                date: DateUtils.dateOnly(DateTime.now()),
                                hadMaterial: true,
                              ),
                          child: Text('today'.tr()),
                        ),
                        FilledButton.icon(
                          onPressed: () => _addMaterialLog(context, ref),
                          icon: const Icon(Icons.add),
                          label: Text('add'.tr()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (logs.isEmpty)
              EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'empty_material'.tr(),
              )
            else
              for (final log in logs)
                Dismissible(
                  key: ValueKey('material-${log.id}'),
                  direction: DismissDirection.endToStart,
                  background: const _DeleteBackground(),
                  confirmDismiss: (_) => showConfirmDialog(
                    context: context,
                    title: 'confirm_delete'.tr(
                      namedArgs: {
                        'name': DateFormat.yMMMd(context.locale.toLanguageTag())
                            .format(log.date),
                      },
                    ),
                    body: log.hadMaterial
                        ? 'had_material'.tr()
                        : 'missing_material'.tr(),
                  ),
                  onDismissed: (_) =>
                      ref.read(materialRepositoryProvider).deleteLog(log.id),
                  child: Card(
                    child: ListTile(
                      onTap: () => _editMaterialLog(context, ref, log),
                      title: Text(
                        DateFormat.yMMMd(context.locale.toLanguageTag())
                            .format(log.date),
                      ),
                      subtitle: Text(
                        log.hadMaterial
                            ? 'had_material'.tr()
                            : 'missing_material'.tr(),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () =>
                                _editMaterialLog(context, ref, log),
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: 'edit'.tr(),
                          ),
                          Switch(
                            value: log.hadMaterial,
                            onChanged: (value) => ref
                                .read(materialRepositoryProvider)
                                .saveLog(
                                  studentId: studentId,
                                  date: log.date,
                                  hadMaterial: value,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
      error: (error, stackTrace) =>
          AppErrorState(error: error, stackTrace: stackTrace),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> _addMaterialLog(BuildContext context, WidgetRef ref) async {
    final result = await showMaterialLogEditorSheet(
      context: context,
      initialDate: DateTime.now(),
      initialHadMaterial: true,
      title: 'material'.tr(),
    );
    if (result == null) {
      return;
    }

    await ref
        .read(materialRepositoryProvider)
        .saveLog(
          studentId: studentId,
          date: result.date,
          hadMaterial: result.hadMaterial,
        );
  }

  Future<void> _editMaterialLog(
    BuildContext context,
    WidgetRef ref,
    MaterialLog log,
  ) async {
    final result = await showMaterialLogEditorSheet(
      context: context,
      initialDate: log.date,
      initialHadMaterial: log.hadMaterial,
      title: 'edit_material'.tr(),
    );
    if (result == null) {
      return;
    }

    await ref
        .read(materialRepositoryProvider)
        .updateLog(
          id: log.id,
          studentId: log.studentId,
          date: result.date,
          hadMaterial: result.hadMaterial,
        );
  }
}

class _HomeworkTab extends ConsumerWidget {
  const _HomeworkTab({required this.studentId, required this.homeworkValue});

  final int studentId;
  final AsyncValue<List<HomeworkLog>> homeworkValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return homeworkValue.when(
      data: (logs) {
        final hadHomeworkCount = logs.where((log) => log.hadHomework).length;
        final percentage = logs.isEmpty
            ? 0
            : ((hadHomeworkCount / logs.length) * 100).round();

        return ListView(
          padding: screenPadding(context),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'homework_summary'.tr(
                        namedArgs: {
                          'count': hadHomeworkCount.toString(),
                          'total': logs.length.toString(),
                          'percent': percentage.toString(),
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => ref
                              .read(homeworkRepositoryProvider)
                              .saveLog(
                                studentId: studentId,
                                date: DateUtils.dateOnly(DateTime.now()),
                                hadHomework: true,
                              ),
                          child: Text('today'.tr()),
                        ),
                        FilledButton.icon(
                          onPressed: () => _addHomeworkLog(context, ref),
                          icon: const Icon(Icons.add),
                          label: Text('add'.tr()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (logs.isEmpty)
              EmptyState(
                icon: Icons.assignment_turned_in_outlined,
                title: 'empty_homework'.tr(),
              )
            else
              for (final log in logs)
                Dismissible(
                  key: ValueKey('homework-${log.id}'),
                  direction: DismissDirection.endToStart,
                  background: const _DeleteBackground(),
                  confirmDismiss: (_) => showConfirmDialog(
                    context: context,
                    title: 'confirm_delete'.tr(
                      namedArgs: {
                        'name': DateFormat.yMMMd(context.locale.toLanguageTag())
                            .format(log.date),
                      },
                    ),
                    body: log.hadHomework
                        ? 'had_homework'.tr()
                        : 'missing_homework'.tr(),
                  ),
                  onDismissed: (_) =>
                      ref.read(homeworkRepositoryProvider).deleteLog(log.id),
                  child: Card(
                    child: ListTile(
                      onTap: () => _editHomeworkLog(context, ref, log),
                      title: Text(
                        DateFormat.yMMMd(context.locale.toLanguageTag())
                            .format(log.date),
                      ),
                      subtitle: Text(
                        log.hadHomework
                            ? 'had_homework'.tr()
                            : 'missing_homework'.tr(),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () =>
                                _editHomeworkLog(context, ref, log),
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: 'edit'.tr(),
                          ),
                          Switch(
                            value: log.hadHomework,
                            onChanged: (value) => ref
                                .read(homeworkRepositoryProvider)
                                .saveLog(
                                  studentId: studentId,
                                  date: log.date,
                                  hadHomework: value,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
      error: (error, stackTrace) =>
          AppErrorState(error: error, stackTrace: stackTrace),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> _addHomeworkLog(BuildContext context, WidgetRef ref) async {
    final result = await showHomeworkLogEditorSheet(
      context: context,
      initialDate: DateTime.now(),
      initialHadHomework: true,
      title: 'homework'.tr(),
    );
    if (result == null) {
      return;
    }

    await ref
        .read(homeworkRepositoryProvider)
        .saveLog(
          studentId: studentId,
          date: result.date,
          hadHomework: result.hadHomework,
        );
  }

  Future<void> _editHomeworkLog(
    BuildContext context,
    WidgetRef ref,
    HomeworkLog log,
  ) async {
    final result = await showHomeworkLogEditorSheet(
      context: context,
      initialDate: log.date,
      initialHadHomework: log.hadHomework,
      title: 'edit_homework'.tr(),
    );
    if (result == null) {
      return;
    }

    await ref
        .read(homeworkRepositoryProvider)
        .updateLog(
          id: log.id,
          studentId: log.studentId,
          date: result.date,
          hadHomework: result.hadHomework,
        );
  }
}

class _StudentNotesTab extends ConsumerWidget {
  const _StudentNotesTab({
    required this.studentId,
    required this.notesValue,
    required this.groups,
    required this.students,
  });

  final int studentId;
  final AsyncValue<List<TeacherNote>> notesValue;
  final List<Group> groups;
  final List<Student> students;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortField = ref.watch(studentSortFieldProvider);
    return notesValue.when(
      data: (notes) {
        final studentsById = {
          for (final student in students) student.id: student,
        };
        return ListView(
          padding: screenPadding(context),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () => _addNote(context, ref),
                icon: const Icon(Icons.add),
                label: Text('add_note'.tr()),
              ),
            ),
            const SizedBox(height: 12),
            if (notes.isEmpty)
              EmptyState(
                icon: Icons.sticky_note_2_outlined,
                title: 'empty_notes'.tr(),
              )
            else
              for (final note in notes)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.small),
                  child: Dismissible(
                    key: ValueKey('note-${note.id}'),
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
                          ref.read(noteRepositoryProvider).archiveNote(note.id);
                          return;
                        case DismissDirection.endToStart:
                          ref.read(noteRepositoryProvider).deleteNote(note.id);
                          return;
                        case DismissDirection.none:
                        case DismissDirection.down:
                        case DismissDirection.up:
                        case DismissDirection.horizontal:
                        case DismissDirection.vertical:
                          return;
                      }
                    },
                    child: Builder(
                      builder: (context) {
                        final relatedStudents = [
                          for (final linkedStudentId in noteStudentIds(note))
                            if (linkedStudentId != studentId &&
                                studentsById[linkedStudentId] != null)
                              studentsById[linkedStudentId]!,
                        ];
                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(
                              AppRadii.xLarge,
                            ),
                            onTap: () => _editNote(context, ref, note),
                            child: Padding(
                              padding: appCardPadding,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (note.isTodo) ...[
                                        Checkbox(
                                          value: note.todoDone,
                                          onChanged: (value) => ref
                                              .read(noteRepositoryProvider)
                                              .toggleTodo(note, value ?? false),
                                        ),
                                        const SizedBox(
                                          width: AppSpacing.xSmall,
                                        ),
                                      ],
                                      Expanded(
                                        child: Text(
                                          note.body,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.medium),
                                      IconButton(
                                        onPressed: () =>
                                            _editNote(context, ref, note),
                                        icon: const Icon(Icons.edit_outlined),
                                        tooltip: 'edit'.tr(),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.medium),
                                  Wrap(
                                    spacing: AppSpacing.small,
                                    runSpacing: AppSpacing.small,
                                    children: [
                                      if (note.isTodo)
                                        Chip(
                                          label: Text(
                                            note.todoDone
                                                ? 'done'.tr()
                                                : 'todo'.tr(),
                                          ),
                                        ),
                                      for (final linkedStudent
                                          in relatedStudents)
                                        Chip(
                                          avatar: StudentAvatar(
                                            student: linkedStudent,
                                            size: 20,
                                          ),
                                          label: Text(
                                            studentDisplayName(
                                              firstName:
                                                  linkedStudent.firstName,
                                              lastName: linkedStudent.lastName,
                                              callName: linkedStudent.callName,
                                              sortField: sortField,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.medium),
                                  Text(
                                    DateFormat.yMMMd(
                                      context.locale.toLanguageTag(),
                                    ).format(note.createdAt),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
          ],
        );
      },
      error: (error, stackTrace) =>
          AppErrorState(error: error, stackTrace: stackTrace),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> _addNote(BuildContext context, WidgetRef ref) async {
    final result = await showNoteEditorSheet(
      context: context,
      groups: groups,
      students: students,
      initialStudentIds: [studentId],
    );
    if (result == null) {
      return;
    }

    await ref
        .read(noteRepositoryProvider)
        .saveNote(
          body: result.body,
          groupId: result.groupId,
          studentIds: result.studentIds,
          isTodo: result.isTodo,
          createdAt: result.createdAt,
        );
  }

  Future<void> _editNote(
    BuildContext context,
    WidgetRef ref,
    TeacherNote note,
  ) async {
    final result = await showNoteEditorSheet(
      context: context,
      groups: groups,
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
  }
}

class _ListsTab extends ConsumerWidget {
  const _ListsTab({required this.studentId, required this.listItemsValue});

  final int studentId;
  final AsyncValue<List<({Checklist list, ChecklistItem item})>> listItemsValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return listItemsValue.when(
      data: (entries) {
        if (entries.isEmpty) {
          return EmptyState(
            icon: Icons.checklist_outlined,
            title: 'empty_student_lists'.tr(),
          );
        }

        return ListView(
          padding: screenPadding(context),
          children: [
            for (final entry in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.small),
                child: _ListItemTile(item: entry),
              ),
          ],
        );
      },
      error: (error, stackTrace) =>
          AppErrorState(error: error, stackTrace: stackTrace),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}

class _ListItemTile extends ConsumerWidget {
  const _ListItemTile({required this.item});

  final ({Checklist list, ChecklistItem item}) item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checkedAt = item.item.checkedAt;
    final checked = checkedAt != null;

    void toggle(bool value) => ref
        .read(listRepositoryProvider)
        .toggleItem(itemId: item.item.id, checked: value);

    return Card(
      child: ListTile(
        onTap: () => toggle(!checked),
        title: Text(item.list.name),
        subtitle: checkedAt == null
            ? null
            : Text(
                MaterialLocalizations.of(context).formatMediumDate(checkedAt),
              ),
        trailing: Checkbox(
          value: checked,
          onChanged: (value) => toggle(value ?? false),
        ),
      ),
    );
  }
}

class _AttendanceTab extends ConsumerWidget {
  const _AttendanceTab({
    required this.studentId,
    required this.attendanceValue,
    required this.stats,
  });

  /// The student's attendance counted against the group's lessons, which
  /// is where the present count comes from: present students often have no
  /// entry of their own.
  final StudentAttendanceStats stats;

  final int studentId;
  final AsyncValue<List<AttendanceLog>> attendanceValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return attendanceValue.when(
      data: (logs) {
        final dateFormat = DateFormat.yMMMd(context.locale.toLanguageTag());
        final absentLogs = logs.where((l) => l.isMissed).toList();
        final activityCount = logs.where((l) => l.isAwayAtActivity).length;
        final examCount = logs.where((l) => l.isAwayAtExam).length;
        final excusedCount = absentLogs.where((l) => l.isExcused).length;
        final unexcusedCount = absentLogs.length - excusedCount;

        return ListView(
          padding: screenPadding(context),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'attendance_summary'.tr(
                        namedArgs: {
                          'absent': absentLogs.length.toString(),
                          'excused': excusedCount.toString(),
                          'unexcused': unexcusedCount.toString(),
                          'present': stats.present.toString(),
                        },
                      ),
                    ),
                    if (activityCount > 0)
                      Text(
                        'attendance_summary_activity'.tr(
                          namedArgs: {'count': activityCount.toString()},
                        ),
                      ),
                    if (examCount > 0)
                      Text(
                        'attendance_summary_exam'.tr(
                          namedArgs: {'count': examCount.toString()},
                        ),
                      ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => ref
                              .read(attendanceRepositoryProvider)
                              .markAbsent(
                                studentId: studentId,
                                date: DateUtils.dateOnly(DateTime.now()),
                              ),
                          child: Text('today'.tr()),
                        ),
                        FilledButton.icon(
                          onPressed: () => _addAbsence(context, ref),
                          icon: const Icon(Icons.add),
                          label: Text('add'.tr()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (logs.isEmpty)
              EmptyState(
                icon: Icons.event_available_outlined,
                title: 'empty_attendance'.tr(),
              )
            else ...[
              if (absentLogs.isNotEmpty) _AttendanceBarChart(logs: absentLogs),
              if (absentLogs.isNotEmpty) const SizedBox(height: 12),
              for (final log in logs)
                Dismissible(
                  key: ValueKey('attendance-${log.id}'),
                  direction: DismissDirection.endToStart,
                  background: const _DeleteBackground(),
                  confirmDismiss: (_) => showConfirmDialog(
                    context: context,
                    title: 'confirm_delete'.tr(
                      namedArgs: {'name': dateFormat.format(log.date)},
                    ),
                    body: log.isAbsent
                        ? (log.isAwayAtExam
                                  ? 'exam_elsewhere'
                                  : log.isActivity
                                  ? 'activity'
                                  : log.isExcused
                                  ? 'excused'
                                  : 'unexcused')
                              .tr()
                        : 'present'.tr(),
                  ),
                  onDismissed: (_) => ref
                      .read(attendanceRepositoryProvider)
                      .clearAbsence(studentId: studentId, date: log.date),
                  child: _AttendanceLogTile(
                    log: log,
                    dateFormat: dateFormat,
                    onDelete: () => ref
                        .read(attendanceRepositoryProvider)
                        .clearAbsence(studentId: studentId, date: log.date),
                    onToggleExcused: (excused) => ref
                        .read(attendanceRepositoryProvider)
                        .setExcused(
                          studentId: studentId,
                          date: log.date,
                          excused: excused,
                        ),
                  ),
                ),
            ],
          ],
        );
      },
      error: (error, stackTrace) =>
          AppErrorState(error: error, stackTrace: stackTrace),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> _addAbsence(BuildContext context, WidgetRef ref) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (selected == null) return;

    await ref
        .read(attendanceRepositoryProvider)
        .markAbsent(studentId: studentId, date: DateUtils.dateOnly(selected));
  }
}

class _AttendanceLogTile extends StatelessWidget {
  const _AttendanceLogTile({
    required this.log,
    required this.dateFormat,
    required this.onDelete,
    required this.onToggleExcused,
  });

  final AttendanceLog log;
  final DateFormat dateFormat;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleExcused;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isAbsent = log.isAbsent;
    final isExcused = log.isExcused;

    final Color statusColor;
    final IconData statusIcon;
    final String statusLabel;

    if (!isAbsent && log.isLate) {
      statusColor = colorScheme.secondary;
      statusIcon = Icons.schedule_outlined;
      statusLabel = 'late'.tr();
    } else if (!isAbsent) {
      statusColor = colorScheme.primary;
      statusIcon = Icons.event_available_outlined;
      statusLabel = 'present'.tr();
    } else if (log.isAwayAtExam) {
      statusColor = colorScheme.secondary;
      statusIcon = Icons.quiz_outlined;
      statusLabel = 'exam_elsewhere'.tr();
    } else if (log.isActivity) {
      statusColor = colorScheme.secondary;
      statusIcon = Icons.event_outlined;
      statusLabel = 'activity'.tr();
    } else if (isExcused) {
      statusColor = colorScheme.tertiary;
      statusIcon = Icons.event_busy_outlined;
      statusLabel = 'excused'.tr();
    } else {
      statusColor = colorScheme.error;
      statusIcon = Icons.event_busy_outlined;
      statusLabel = 'unexcused'.tr();
    }

    return Card(
      child: ListTile(
        leading: Icon(statusIcon, color: statusColor),
        title: Text(dateFormat.format(log.date)),
        subtitle: Text(statusLabel, style: TextStyle(color: statusColor)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isAbsent)
              IconButton(
                onPressed: () => onToggleExcused(!isExcused),
                icon: Icon(
                  isExcused
                      ? Icons.check_circle_outline
                      : Icons.unpublished_outlined,
                ),
                tooltip: isExcused ? 'unexcused'.tr() : 'excused'.tr(),
                color: isExcused ? colorScheme.tertiary : null,
              ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'delete'.tr(),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceBarChart extends StatelessWidget {
  const _AttendanceBarChart({required this.logs});

  final List<AttendanceLog> logs;

  @override
  Widget build(BuildContext context) {
    final monthlyCounts = <(int year, int month), int>{};
    for (final log in logs) {
      final key = (log.date.year, log.date.month);
      monthlyCounts[key] = (monthlyCounts[key] ?? 0) + 1;
    }

    final sortedMonths = monthlyCounts.keys.toList()
      ..sort((a, b) {
        final yearCmp = a.$1.compareTo(b.$1);
        return yearCmp != 0 ? yearCmp : a.$2.compareTo(b.$2);
      });

    final maxCount = monthlyCounts.values.reduce(math.max).toDouble();

    final barGroups = [
      for (var i = 0; i < sortedMonths.length; i++)
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: monthlyCounts[sortedMonths[i]]!.toDouble(),
              color: Theme.of(context).colorScheme.primary,
              width: 16,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ],
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'absences_per_month'.tr(),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  maxY: maxCount + 1,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(),
                    topTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          if (value != value.roundToDouble()) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            value.toInt().toString(),
                            style: Theme.of(context).textTheme.labelSmall,
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (value, meta) {
                          final index = value.round();
                          if (index < 0 || index >= sortedMonths.length) {
                            return const SizedBox.shrink();
                          }
                          final month = sortedMonths[index];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat.MMM(
                                Localizations.localeOf(context).toLanguageTag(),
                              ).format(DateTime(month.$1, month.$2)),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: barGroups,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
