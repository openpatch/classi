import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../reviews/lesson_review.dart';
import '../reviews/review_providers.dart';
import 'lesson_schedule.dart';

/// A group's weekly timetable: the slots it saved, or — when it has none —
/// the pattern inferred from the lessons it already holds. Lets a teacher who
/// never opened the schedule editor still get a useful date suggestion.
final groupScheduleProvider = Provider.autoDispose
    .family<AsyncValue<List<LessonSlotDraft>>, int>((ref, groupId) {
      final slotsValue = ref.watch(groupLessonSlotsProvider(groupId));
      final sessionsValue = ref.watch(groupSessionsProvider(groupId));

      return slotsValue.whenData((slots) {
        if (slots.isNotEmpty) {
          return [for (final slot in slots) LessonSlotDraft.fromSlot(slot)];
        }
        return inferSlotsFromSessions(sessionsValue.value ?? const []);
      });
    });

/// Whether the group's schedule was set up by hand rather than guessed. Drives
/// the wording of the schedule card: a guess is presented as a suggestion.
final groupHasSavedScheduleProvider = Provider.autoDispose.family<bool, int>(
  (ref, groupId) =>
      ref.watch(groupLessonSlotsProvider(groupId)).value?.isNotEmpty ?? false,
);

/// The next lessons the schedule proposes, continuing on from the group's last
/// planned lesson rather than from today, so planning several in a row walks
/// the series forward instead of circling back to fill gaps.
final upcomingLessonSuggestionsProvider = Provider.autoDispose
    .family<AsyncValue<List<PlannedLesson>>, int>((ref, groupId) {
      final scheduleValue = ref.watch(groupScheduleProvider(groupId));
      final sessionsValue = ref.watch(groupSessionsProvider(groupId));

      final cancelled = ref.watch(groupCancelledLessonsProvider(groupId));

      return scheduleValue.whenData(
        (slots) => suggestLessons(
          slots,
          plannedDates: [
            for (final session in sessionsValue.value ?? const []) session.date,
          ],
          cancelled: cancelled,
          today: DateTime.now(),
          count: suggestionCount,
        ),
      );
    });

/// The day and first period of the group's cancelled lessons.
final groupCancelledLessonsProvider = Provider.autoDispose
    .family<Set<(DateTime, int)>, int>(
      (ref, groupId) =>
          cancelledOfGroup(ref.watch(cancelledLessonsProvider), groupId),
    );

/// How many upcoming lessons the quick-add offers as one-tap chips.
const int suggestionCount = 4;
