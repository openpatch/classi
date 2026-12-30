import '../../core/database/app_database.dart';
import '../lessons/lesson_periods.dart';

/// How a lesson went.
enum LessonRating {
  good,
  mixed,
  poor;

  static LessonRating? parse(String? value) => values.asNameMap()[value];
}

/// How far a lesson got compared to its plan.
enum LessonProgress {
  done,
  unfinished,
  ahead;

  static LessonProgress? parse(String? value) => values.asNameMap()[value];
}

/// A lesson that was held and still waits for its review.
class OpenReview {
  const OpenReview({
    required this.group,
    required this.date,
    required this.periods,
    required this.topic,
  });

  final Group group;
  final DateTime date;

  /// `null` for a whole-day entry.
  final LessonPeriods? periods;
  final String topic;

  int get periodStart => periods?.start ?? 0;
}

/// A lesson slot that did not take place: the group, the day at midnight and
/// the first period, 0 for a whole-day entry.
typedef CancelledLesson = (int groupId, DateTime date, int periodStart);

/// The lessons marked as cancelled among [reviews]. The mark lives in the
/// review rather than in the session, so it also covers a slot of the weekly
/// schedule nothing was planned for, and planning can leave it out.
Set<CancelledLesson> cancelledLessons(Iterable<LessonReview> reviews) => {
  for (final review in reviews)
    if (review.cancelled)
      (review.groupId, _day(review.date), review.periodStart),
};

/// Whether the group's lesson starting in [periodStart] on [date] is among
/// [cancelled], either itself or because its whole day is.
bool isLessonCancelled(
  Set<CancelledLesson> cancelled, {
  required int groupId,
  required DateTime date,
  required int periodStart,
}) =>
    cancelled.contains((groupId, _day(date), periodStart)) ||
    cancelled.contains((groupId, _day(date), 0));

/// Day and first period of [groupId]'s lessons among [cancelled].
Set<(DateTime, int)> cancelledOfGroup(
  Set<CancelledLesson> cancelled,
  int groupId,
) => {
  for (final (group, date, periodStart) in cancelled)
    if (group == groupId) (date, periodStart),
};

/// The day reviews are asked for from: a week before the first review was
/// ever written, or a week before [now] while there is none. Lessons from
/// before the teacher started with reviews never pile up as open. Cancelled
/// lessons do not count as a start: a WebUntis sync marks them too.
DateTime reviewsStart(List<LessonReview> reviews, DateTime now) {
  var first = now;
  for (final review in reviews) {
    if (review.cancelled) continue;
    if (review.createdAt.isBefore(first)) first = review.createdAt;
  }
  return DateTime(first.year, first.month, first.day - 7);
}

/// The lessons among [sessions] that are over at [now] and have no review,
/// newest first.
///
/// A lesson recorded under several grade categories counts once, and a
/// whole-day entry is ignored on days that also have a lesson with periods.
List<OpenReview> openReviews({
  required List<Session> sessions,
  required List<LessonReview> reviews,
  required Map<int, Group> groups,
  required BellTimes bellTimes,
  required DateTime now,
}) {
  final start = reviewsStart(reviews, now);
  final today = DateTime(now.year, now.month, now.day);
  final reviewed = {
    for (final r in reviews) (r.groupId, _day(r.date), r.periodStart),
  };
  final cancelled = cancelledLessons(reviews);
  final withPeriods = {
    for (final s in sessions)
      if (s.periodStart > 0) (s.groupId, _day(s.date)),
  };

  final open = <(int, DateTime, int), OpenReview>{};
  for (final session in sessions) {
    final date = _day(session.date);
    final group = groups[session.groupId];
    final key = (session.groupId, date, session.periodStart);
    if (group == null ||
        date.isBefore(start) ||
        date.isAfter(today) ||
        reviewed.contains(key) ||
        isLessonCancelled(
          cancelled,
          groupId: session.groupId,
          date: date,
          periodStart: session.periodStart,
        )) {
      continue;
    }
    LessonPeriods? periods;
    if (session.periodStart > 0) {
      periods = (
        start: session.periodStart,
        end: session.periodEnd < session.periodStart
            ? session.periodStart
            : session.periodEnd,
      );
      final minutes = lessonMinutes(periods, date.weekday, bellTimes);
      if (date == today &&
          minutes != null &&
          now.hour * 60 + now.minute < minutes.end) {
        continue;
      }
    } else if (withPeriods.contains((session.groupId, date))) {
      continue;
    }
    final topic = session.label.trim();
    if (topic.isEmpty && open.containsKey(key)) continue;
    open[key] = OpenReview(
      group: group,
      date: date,
      periods: periods,
      topic: topic,
    );
  }
  return open.values.toList()..sort((a, b) {
    final byDate = b.date.compareTo(a.date);
    return byDate != 0 ? byDate : b.periodStart.compareTo(a.periodStart);
  });
}

DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);
