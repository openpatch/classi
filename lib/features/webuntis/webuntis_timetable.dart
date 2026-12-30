import '../lessons/lesson_support.dart';
import 'webuntis_link.dart';
import 'webuntis_models.dart';

typedef WebUntisScheduledLesson = ({
  DateTime date,
  int periodStart,
  int periodEnd,
});

/// A timetable together with the bell times needed to read school periods.
class WebUntisTimetable {
  const WebUntisTimetable({required this.periods, required this.timeGrid});

  final List<WebUntisPeriod> periods;
  final WebUntisTimeGrid timeGrid;

  ({int first, int last})? _span(WebUntisPeriod period) {
    final date = normalizeLessonDate(period.startDateTime);
    final units = timeGrid.unitsByWeekday[date.weekday] ?? const [];
    final first = timeGrid.periodAt(period.startDateTime);
    final last = timeGrid.periodAt(
      period.endDateTime.subtract(const Duration(milliseconds: 1)),
    );
    if (first == null ||
        last == null ||
        last < first ||
        !period.endDateTime.isAfter(period.startDateTime) ||
        normalizeLessonDate(period.endDateTime) != date ||
        last > units.length) {
      return null;
    }
    return (first: first, last: last);
  }

  /// Resolves a group's dated lessons, joining adjacent periods into blocks.
  /// Cancelled lessons are excluded. Lessons outside the bell times are
  /// counted separately so the import can explain why they were left out.
  ({List<WebUntisScheduledLesson> lessons, int unmapped}) lessonsFor({
    required WebUntisGroupLink link,
    required DateTime start,
    required DateTime end,
  }) {
    final from = normalizeLessonDate(start);
    final to = normalizeLessonDate(end);
    final byDate = <DateTime, Set<int>>{};
    var unmapped = 0;

    for (final period in periods) {
      if (period.cancelled || !link.includes(period)) continue;
      final date = normalizeLessonDate(period.startDateTime);
      if (date.isBefore(from) || date.isAfter(to)) continue;
      final span = _span(period);
      if (span == null) {
        unmapped++;
        continue;
      }
      byDate.putIfAbsent(date, () => {}).addAll([
        for (var number = span.first; number <= span.last; number++) number,
      ]);
    }

    return (lessons: _blocks(byDate), unmapped: unmapped);
  }

  /// The blocks of a group's lessons that WebUntis cancelled, joined like
  /// those of [lessonsFor]. A period that is still held some other way, such
  /// as by a replacement lesson of the same group, is not among them.
  List<WebUntisScheduledLesson> cancelledLessonsFor({
    required WebUntisGroupLink link,
    required DateTime start,
    required DateTime end,
  }) {
    final from = normalizeLessonDate(start);
    final to = normalizeLessonDate(end);
    final byDate = <DateTime, Set<int>>{};
    for (final period in periods) {
      if (!period.cancelled || !link.includes(period)) continue;
      final date = normalizeLessonDate(period.startDateTime);
      if (date.isBefore(from) || date.isAfter(to)) continue;
      final span = _span(period);
      if (span == null) continue;
      for (var number = span.first; number <= span.last; number++) {
        if (isCancelled(
          link: link,
          lesson: (date: date, periodStart: number, periodEnd: number),
        )) {
          byDate.putIfAbsent(date, () => {}).add(number);
        }
      }
    }
    return _blocks(byDate);
  }

  /// Whether WebUntis cancelled [lesson] entirely: it has lessons for the
  /// group there and none of them is held. A lesson WebUntis does not know at
  /// all is not cancelled, and neither is one on a day where a held lesson
  /// could not be matched to the bell times. A [lesson] without periods
  /// stands for the whole day.
  bool isCancelled({
    required WebUntisGroupLink link,
    required WebUntisScheduledLesson lesson,
  }) {
    final date = normalizeLessonDate(lesson.date);
    var cancelled = false;
    for (final period in periods) {
      if (!link.includes(period) ||
          normalizeLessonDate(period.startDateTime) != date) {
        continue;
      }
      final span = _span(period);
      if (span == null) {
        if (!period.cancelled) return false;
        if (lesson.periodStart > 0) continue;
      } else if (lesson.periodStart > 0 &&
          (span.first > lesson.periodEnd || span.last < lesson.periodStart)) {
        continue;
      }
      if (!period.cancelled) return false;
      cancelled = true;
    }
    return cancelled;
  }

  /// Joins adjacent period numbers of each day into lessons, in order.
  static List<WebUntisScheduledLesson> _blocks(Map<DateTime, Set<int>> byDate) {
    final lessons = <WebUntisScheduledLesson>[];
    final dates = byDate.keys.toList()..sort();
    for (final date in dates) {
      final numbers = byDate[date]!.toList()..sort();
      var first = numbers.first;
      var last = first;
      for (final number in numbers.skip(1)) {
        if (number == last + 1) {
          last = number;
        } else {
          lessons.add((date: date, periodStart: first, periodEnd: last));
          first = last = number;
        }
      }
      lessons.add((date: date, periodStart: first, periodEnd: last));
    }
    return lessons;
  }

  /// The periods of [link] that make up [lesson], in time order: those on its
  /// day whose school periods overlap its block. Cancelled lessons are
  /// left out, as in [lessonsFor].
  List<WebUntisPeriod> periodsOf({
    required WebUntisGroupLink link,
    required WebUntisScheduledLesson lesson,
  }) {
    final date = normalizeLessonDate(lesson.date);
    return [
      for (final period in periods)
        if (!period.cancelled &&
            link.includes(period) &&
            normalizeLessonDate(period.startDateTime) == date)
          if (_span(period) case final span?
              when span.first <= lesson.periodEnd &&
                  span.last >= lesson.periodStart)
            period,
    ]..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
  }
}
