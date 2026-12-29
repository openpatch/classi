import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/theme/app_ui.dart';
import '../../shared/utils/grade_categories.dart';
import '../schedule/lesson_schedule.dart' show formatPeriodRange;
import 'review_providers.dart';
import 'review_sheet.dart';

/// The lessons still waiting for a review. Takes no space when there are
/// none.
class OpenReviewsCard extends ConsumerStatefulWidget {
  const OpenReviewsCard({super.key});

  @override
  ConsumerState<OpenReviewsCard> createState() => _OpenReviewsCardState();
}

class _OpenReviewsCardState extends ConsumerState<OpenReviewsCard> {
  static const _collapsedCount = 3;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    // Keeps the export running from the start screen on.
    ref.listen(reviewExportProvider, (_, _) {});
    final open = ref.watch(openReviewsProvider);
    if (open.isEmpty) return const SizedBox.shrink();

    final dateFormat = DateFormat.MMMEd(context.locale.toLanguageTag());
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.large),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.large),
              child: Text(
                'reviews_open'.tr(namedArgs: {'count': '${open.length}'}),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final review in _expanded ? open : open.take(_collapsedCount))
              ListTile(
                leading: Icon(
                  Icons.rate_review_outlined,
                  color: colorFromHex(review.group.colorHex),
                ),
                title: Text(
                  [
                    review.group.name,
                    if (review.topic.isNotEmpty) review.topic,
                  ].join(' · '),
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  [
                    dateFormat.format(review.date),
                    if (review.periods case final periods?)
                      'periods_short'.tr(
                        namedArgs: {
                          'periods': formatPeriodRange(
                            periods.start,
                            periods.end,
                          ),
                        },
                      ),
                  ].join(' · '),
                ),
                onTap: () => showReviewSheet(
                  context,
                  ref,
                  groupId: review.group.id,
                  groupName: review.group.name,
                  date: review.date,
                  periodStart: review.periodStart,
                  topic: review.topic,
                ),
              ),
            if (open.length > _collapsedCount)
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text((_expanded ? 'show_less' : 'show_all').tr()),
              ),
          ],
        ),
      ),
    );
  }
}
