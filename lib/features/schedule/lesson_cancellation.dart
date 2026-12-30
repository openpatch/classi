import 'dart:developer' as developer;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../reviews/review_providers.dart';
import '../webuntis/webuntis_lesson_sync.dart';

/// Marks a lesson as cancelled, or takes the mark back. Asks first when the
/// lesson already has a written review, which marking would drop.
Future<void> setLessonCancelled({
  required BuildContext context,
  required WidgetRef ref,
  required int groupId,
  required DateTime date,
  required int periodStart,
  required bool cancelled,
}) async {
  final reviews = ref.read(lessonReviewRepositoryProvider);
  try {
    if (!cancelled) {
      await reviews.clearCancelled(
        groupId: groupId,
        date: date,
        periodStart: periodStart,
      );
      return;
    }
    final review = await reviews.find(
      groupId: groupId,
      date: date,
      periodStart: periodStart,
    );
    if (review != null && !review.cancelled) {
      if (!context.mounted) return;
      final confirmed = await showConfirmDialog(
        context: context,
        title: 'mark_lesson_cancelled'.tr(),
        body: 'mark_lesson_cancelled_review_body'.tr(),
      );
      if (!confirmed) return;
    }
    await reviews.markCancelled(
      groupId: groupId,
      date: date,
      periodStart: periodStart,
    );
  } catch (e, st) {
    _log('Failed to change whether a lesson is cancelled', e, st);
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

/// Looks up a lesson that was just planned in WebUntis and, when it is
/// cancelled there, says so and offers to mark it. Planning never waits for
/// this, and a failed lookup stays silent: the lesson is saved either way.
Future<void> checkPlannedLessonInWebUntis({
  required BuildContext context,
  required WidgetRef ref,
  required int groupId,
  required DateTime date,
  required int periodStart,
  required int periodEnd,
}) async {
  // Taken before the first await: the screen may be gone by the time
  // WebUntis answers.
  final sync = ref.read(webUntisLessonSyncProvider);
  final reviews = ref.read(lessonReviewRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final cancelled = await sync.isCancelled(
      groupId: groupId,
      date: date,
      periodStart: periodStart,
      periodEnd: periodEnd,
    );
    if (!cancelled || !messenger.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text('lesson_cancelled_in_webuntis'.tr()),
        duration: const Duration(seconds: 10),
        persist: false,
        action: SnackBarAction(
          label: 'mark_lesson_cancelled'.tr(),
          onPressed: () => reviews.markCancelled(
            groupId: groupId,
            date: date,
            periodStart: periodStart,
          ),
        ),
      ),
    );
  } catch (e, st) {
    _log('Failed to look up a planned lesson in WebUntis', e, st);
  }
}

void _log(String message, Object error, StackTrace stackTrace) => developer.log(
  message,
  name: 'classi.lesson_cancellation',
  level: 1000,
  error: error,
  stackTrace: stackTrace,
);
