import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../shared/theme/app_ui.dart';
import '../attachments/attachment_providers.dart';
import '../attachments/data/attachment_repository.dart';
import '../lessons/lesson_support.dart';
import '../materials/material_providers.dart';
import 'lesson_review.dart';
import 'review_providers.dart';

/// Asks for the review of one lesson, or shows the one already written.
Future<void> showReviewSheet(
  BuildContext context,
  WidgetRef ref, {
  required int groupId,
  required String groupName,
  required DateTime date,
  required int periodStart,
  String topic = '',
}) async {
  final existing = await ref
      .read(lessonReviewRepositoryProvider)
      .find(groupId: groupId, date: date, periodStart: periodStart);
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => ReviewSheet(
      groupId: groupId,
      groupName: groupName,
      date: normalizeLessonDate(date),
      periodStart: periodStart,
      topic: topic,
      existing: existing,
    ),
  );
}

class ReviewSheet extends ConsumerStatefulWidget {
  const ReviewSheet({
    required this.groupId,
    required this.groupName,
    required this.date,
    required this.periodStart,
    required this.topic,
    this.existing,
    super.key,
  });

  final int groupId;
  final String groupName;
  final DateTime date;
  final int periodStart;
  final String topic;
  final LessonReview? existing;

  @override
  ConsumerState<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<ReviewSheet> {
  late LessonRating? _rating = LessonRating.parse(widget.existing?.rating);
  late LessonProgress? _progress = LessonProgress.parse(
    widget.existing?.progress,
  );
  late String? _issueSource = widget.existing?.issueSource;
  late final _continueAt = TextEditingController(
    text: widget.existing?.continueAt,
  );
  late final _issue = TextEditingController(text: widget.existing?.issue);
  late final _nextTime = TextEditingController(text: widget.existing?.nextTime);

  @override
  void dispose() {
    _continueAt.dispose();
    _issue.dispose();
    _nextTime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = DateFormat.yMMMEd(context.locale.toLanguageTag())
        .format(widget.date);
    final sources = _issueSources();

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xxLarge,
        0,
        AppSpacing.xxLarge,
        AppSpacing.xxLarge + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${widget.groupName} · $date',
            style: theme.textTheme.titleLarge,
          ),
          if (widget.topic.isNotEmpty) Text(widget.topic),
          const SizedBox(height: AppSpacing.large),
          Text('review_rating'.tr(), style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.small),
          _choice(
            LessonRating.values,
            _rating,
            (value) => 'review_rating_${value.name}',
            (value) => _rating = value,
          ),
          const SizedBox(height: AppSpacing.large),
          Text('review_progress'.tr(), style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.small),
          _choice(
            LessonProgress.values,
            _progress,
            (value) => 'review_progress_${value.name}',
            (value) => _progress = value,
          ),
          const SizedBox(height: AppSpacing.medium),
          _field(_continueAt, 'review_continue_at'),
          const SizedBox(height: AppSpacing.medium),
          _field(_issue, 'review_issue', onChanged: (_) => setState(() {})),
          if (_issue.text.trim().isNotEmpty && sources.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.medium),
            DropdownButtonFormField<String>(
              initialValue: _issueSource,
              isExpanded: true,
              decoration: InputDecoration(labelText: 'review_issue_in'.tr()),
              items: [
                for (final MapEntry(key: value, value: label)
                    in sources.entries)
                  DropdownMenuItem(
                    value: value,
                    child: Text(label, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => _issueSource = value,
            ),
          ],
          const SizedBox(height: AppSpacing.medium),
          _field(_nextTime, 'review_next_time'),
          const SizedBox(height: AppSpacing.small),
          Text('review_no_names'.tr(), style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.large),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.small,
            runSpacing: AppSpacing.small,
            children: [
              TextButton.icon(
                onPressed: _markCancelled,
                icon: const Icon(Icons.event_busy_outlined),
                label: Text('review_cancelled'.tr()),
              ),
              FilledButton(
                onPressed: _rating == null || _progress == null ? null : _save,
                child: Text('save'.tr()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _choice<T extends Enum>(
    List<T> values,
    T? selected,
    String Function(T) labelKey,
    void Function(T) onSelected,
  ) => Wrap(
    spacing: AppSpacing.small,
    runSpacing: AppSpacing.small,
    children: [
      for (final value in values)
        ChoiceChip(
          label: Text(labelKey(value).tr()),
          selected: value == selected,
          onSelected: (_) => setState(() => onSelected(value)),
        ),
    ],
  );

  Widget _field(
    TextEditingController controller,
    String labelKey, {
    ValueChanged<String>? onChanged,
  }) => TextField(
    controller: controller,
    onChanged: onChanged,
    minLines: 1,
    maxLines: 4,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(labelText: labelKey.tr()),
  );

  /// What a mistake can be in: the files, links and passages of the day.
  Map<String, String> _issueSources() {
    final attachments =
        ref
            .watch(
              attachmentsProvider(
                LessonAttachments(widget.groupId, widget.date),
              ),
            )
            .value ??
        const [];
    final resources =
        ref
            .watch(lessonResourcesProvider((widget.groupId, widget.date)))
            .value ??
        const [];
    return {
      ?_issueSource: ?_issueSource,
      for (final file in attachments)
        if (file.annotationsJson == null)
          file.sourcePath ?? file.title: file.title,
      for (final resource in resources)
        resource.url ?? resource.title: resource.title,
    };
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    await ref
        .read(lessonReviewRepositoryProvider)
        .save(
          groupId: widget.groupId,
          date: widget.date,
          periodStart: widget.periodStart,
          rating: _rating!,
          progress: _progress!,
          continueAt: _continueAt.text,
          issue: _issue.text,
          issueSource: _issueSource,
          nextTime: _nextTime.text,
        );
    navigator.pop();
  }

  Future<void> _markCancelled() async {
    final navigator = Navigator.of(context);
    await ref
        .read(lessonReviewRepositoryProvider)
        .markCancelled(
          groupId: widget.groupId,
          date: widget.date,
          periodStart: widget.periodStart,
        );
    navigator.pop();
  }
}
