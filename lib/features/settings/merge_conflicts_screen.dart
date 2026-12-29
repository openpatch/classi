import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../../core/sync/conflict_diff_service.dart';
import '../../core/sync/merge_service.dart';
import '../../shared/theme/app_ui.dart';
import '../../shared/widgets/content_constraints.dart';

/// Lets the teacher settle entries that were changed on two devices, one by
/// one. Everything else has no need for a decision and is not shown.
class MergeConflictsScreen extends ConsumerStatefulWidget {
  const MergeConflictsScreen({super.key});

  @override
  ConsumerState<MergeConflictsScreen> createState() =>
      _MergeConflictsScreenState();
}

class _MergeConflictsScreenState extends ConsumerState<MergeConflictsScreen> {
  final Map<String, MergeSide> _choices = {};
  bool _busy = false;

  void _chooseAll(List<MergeConflict> conflicts, MergeSide side) =>
      setState(() => _choices.addAll({for (final c in conflicts) c.key: side}));

  @override
  Widget build(BuildContext context) {
    final conflicts = ref.watch(
      appSessionProvider.select((session) => session.mergeConflicts),
    );
    final complete = conflicts.every((c) => _choices.containsKey(c.key));

    return Scaffold(
      appBar: AppBar(title: Text('merge_conflicts_title'.tr())),
      body: ContentConstraints(
        child: ListView(
          padding: appScreenPadding,
          children: [
            Text('merge_conflicts_explanation'.tr()),
            if (conflicts.length > 1) ...[
              const SizedBox(height: AppSpacing.medium),
              Wrap(
                spacing: AppSpacing.small,
                runSpacing: AppSpacing.small,
                children: [
                  OutlinedButton(
                    onPressed: () =>
                        _chooseAll(conflicts, MergeSide.thisDevice),
                    child: Text('merge_conflicts_all_here'.tr()),
                  ),
                  OutlinedButton(
                    onPressed: () => _chooseAll(conflicts, MergeSide.server),
                    child: Text('merge_conflicts_all_server'.tr()),
                  ),
                ],
              ),
            ],
            for (final conflict in conflicts) ...[
              const SizedBox(height: AppSpacing.medium),
              _ConflictCard(
                conflict: conflict,
                choice: _choices[conflict.key],
                onChoose: (side) =>
                    setState(() => _choices[conflict.key] = side),
              ),
            ],
            const SizedBox(height: AppSpacing.large),
            FilledButton(
              onPressed: complete && !_busy && conflicts.isNotEmpty
                  ? _apply
                  : null,
              child: Text('merge_conflicts_apply'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _apply() async {
    setState(() => _busy = true);
    // The merge replaces the library under every open screen, this one
    // included, so the message has to outlive it.
    final messenger = ScaffoldMessenger.of(context);
    final text = {
      for (final key in [
        'conflict_resolved',
        'merge_conflicts_changed',
        'backup_export_failed',
        'backup_export_busy',
        'backup_export_conflict',
        'database_busy',
        'webdav_not_configured',
      ])
        key: key.tr(),
    };
    final errorCode = await ref
        .read(appSessionProvider)
        .resolveMergeConflicts(_choices);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          text[errorCode ?? 'conflict_resolved'] ??
              text['backup_export_failed']!,
        ),
      ),
    );
    if (mounted) setState(() => _busy = false);
  }
}

class _ConflictCard extends StatelessWidget {
  const _ConflictCard({
    required this.conflict,
    required this.choice,
    required this.onChoose,
  });

  final MergeConflict conflict;
  final MergeSide? choice;
  final ValueChanged<MergeSide> onChoose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = conflict.date;
    return Card(
      child: Padding(
        padding: appCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                ConflictDiffService.displayNameKeyOf(conflict.tableName).tr(),
                if (date != null) DateFormat.yMMMEd(locale).format(date),
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            if (conflict.label.isNotEmpty)
              Text(conflict.label, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.small),
            for (final side in MergeSide.values)
              _VersionTile(
                title: side == MergeSide.thisDevice
                    ? 'merge_side_here'.tr()
                    : 'merge_side_server'.tr(),
                lines: _describe(side, locale),
                selected: choice == side,
                onTap: () => onChoose(side),
              ),
          ],
        ),
      ),
    );
  }

  List<String> _describe(MergeSide side, String locale) {
    if (conflict.kind != MergeConflictKind.edited) {
      final deletedOn = conflict.kind == MergeConflictKind.deletedHere
          ? MergeSide.thisDevice
          : MergeSide.server;
      return [
        side == deletedOn
            ? 'merge_version_deleted'.tr()
            : 'merge_version_kept'.tr(),
      ];
    }
    return [
      for (final field in conflict.fields)
        '${_nameOf(field)} ${_format(field, side, locale)}',
    ];
  }

  /// Some names are questions or end in an ellipsis; no colon after those.
  String _nameOf(MergeFieldDifference field) {
    final name = (_fieldNames[field.column] ?? 'merge_other_field').tr();
    return name.endsWith('?') || name.endsWith('…') ? name : '$name:';
  }

  String _format(MergeFieldDifference field, MergeSide side, String locale) {
    final value = side == MergeSide.thisDevice
        ? field.thisDevice
        : field.server;
    if (value == null || value == '') return 'merge_value_empty'.tr();
    // Structures and references say nothing to a reader.
    if (!_fieldNames.containsKey(field.column)) {
      return 'merge_value_not_shown'.tr();
    }
    if (field.column == 'rating' || field.column == 'progress') {
      return 'review_${field.column}_$value'.tr();
    }
    if (value is int && _flags.contains(field.column)) {
      return (value == 0 ? 'no' : 'yes').tr();
    }
    if (value is int && _dates.contains(field.column)) {
      return DateFormat.yMMMd(locale)
          .format(DateTime.fromMillisecondsSinceEpoch(value * 1000));
    }
    if (value is double) return NumberFormat('0.##', locale).format(value);
    return '$value';
  }

  static const _flags = {
    'is_absent',
    'is_excused',
    'is_late',
    'had_homework',
    'had_material',
    'todo_done',
    'cancelled',
  };

  static const _dates = {'date', 'start_date', 'end_date', 'lesson_date'};

  static const _fieldNames = {
    'value': 'grade',
    'grade': 'grade',
    'grade_override': 'grade',
    'points': 'conflict_diff_exam_scores',
    'first_name': 'first_name',
    'last_name': 'last_name',
    'call_name': 'call_name',
    'name': 'name',
    'title': 'name',
    'label': 'label',
    'session_label': 'label',
    'description': 'merge_field_description',
    'body': 'notes',
    'note': 'notes',
    'origin_note': 'notes',
    'date': 'date',
    'lesson_date': 'date',
    'category_name': 'category',
    'is_absent': 'absent',
    'is_excused': 'excused',
    'is_late': 'late',
    'had_homework': 'homework',
    'had_material': 'conflict_diff_materials',
    'todo_done': 'merge_field_done',
    'cancelled': 'review_cancelled',
    'rating': 'review_rating',
    'progress': 'review_progress',
    'continue_at': 'review_continue_at',
    'issue': 'review_issue',
    'next_time': 'review_next_time',
  };
}

class _VersionTile extends StatelessWidget {
  const _VersionTile({
    required this.title,
    required this.lines,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final List<String> lines;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    selected: selected,
    leading: Icon(
      selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
    ),
    title: Text(title),
    subtitle: Text(lines.join('\n')),
    onTap: onTap,
  );
}
