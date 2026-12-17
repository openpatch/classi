import 'dart:math';

import '../data/exam_repository.dart';
import 'exam_analysis.dart';

enum ExamCsvFormat { raw, responses, summary }

/// Only numbers and fixed enum tokens enter the CSV. Free text (including
/// task titles, grades and custom labels) may identify a person or contain
/// spreadsheet formulas. Numbers are positions, never database keys.
class ExamCsv {
  ExamCsv(ExamPapers papers, Iterable<int> roster, {int? paperId}) {
    final assigned = <int, List<int>>{};
    for (final id in roster) {
      final paper = papers.forStudent(id);
      if (paperId != null && paper.exam.id != paperId) continue;
      if (paper.attendanceOf(id) != ExamAttendance.present) continue;
      final scores = paper.scoresOf(id);
      if (!paper.items.any(
        (i) => i.kind.isScored && i.maxPoints > 0 && scores.containsKey(i.id),
      )) {
        continue;
      }
      (assigned[paper.exam.id] ??= []).add(id);
    }
    for (final (index, paper) in papers.all.indexed) {
      final ids = assigned[paper.exam.id];
      if (ids != null) _analyses[index + 1] = ExamAnalysis.of(paper, ids);
    }
  }

  final _analyses = <int, ExamAnalysis>{};
  bool get isEmpty => _analyses.isEmpty;

  String encode(ExamCsvFormat format) {
    final summary = format == ExamCsvFormat.summary;
    final out = StringBuffer();
    void row(List<Object?> values) {
      out.write(
        values
            .map(
              (v) => switch (v) {
                null => '',
                double n when n == n.truncateToDouble() => n.toInt().toString(),
                _ => v.toString(),
              },
            )
            .join(','),
      );
      out.write('\r\n');
    }

    if (format == ExamCsvFormat.raw) {
      // A variant can have its own rubric, including different maximum scores.
      // Keep its columns separate even when item numbers happen to match.
      final columns = [
        for (final entry in _analyses.entries)
          for (final (i, item) in entry.value.scoredItems.indexed)
            (paper: entry.key, id: item.id!, name: 'P${entry.key}_I${i + 1}'),
      ];
      row(['paper', for (final column in columns) column.name]);
      final responses = [
        for (final entry in _analyses.entries)
          for (final student in entry.value.studentIds)
            (paper: entry.key, scores: entry.value.snapshot.scoresOf(student)),
      ]..shuffle(Random.secure());
      for (final response in responses) {
        row([
          response.paper,
          for (final column in columns)
            column.paper == response.paper ? response.scores[column.id] : null,
        ]);
      }
      return out.toString();
    }

    row([
      'paper',
      'task',
      'kind',
      'item',
      'max_points',
      if (summary) ...[
        'level',
        'responses',
        'points_sum',
        'scored_max_sum',
        'earned_pct',
        'difficulty_pct',
      ] else ...[
        'response',
        'points',
        'exam_points',
        'exam_max_points',
        'complete',
      ],
    ]);
    var response = 0;
    for (final MapEntry(key: paper, value: analysis) in _analyses.entries) {
      final tasks = analysis.taskItems;
      final taskNumbers = {
        for (final (i, key) in tasks.keys.indexed) key: i + 1,
      };
      final items = analysis.scoredItems;
      List<Object> itemFields(int i) => [
        paper,
        taskNumbers[items[i].taskKey]!,
        items[i].kind.name,
        i + 1,
        items[i].maxPoints,
      ];
      if (summary) {
        void aggregate(
          List<Object> fields,
          String level,
          AnalysisEntry<Object> entry,
        ) {
          final pct = entry.percent;
          row([
            ...fields,
            level,
            entry.responses,
            entry.points,
            entry.maxPoints,
            pct?.toStringAsFixed(4),
            pct == null ? null : (100 - pct).toStringAsFixed(4),
          ]);
        }

        for (final task in analysis.tasks) {
          final members = tasks[task.key]!;
          aggregate(
            [
              paper,
              taskNumbers[task.key]!,
              members.first.kind.name,
              '',
              members.fold<double>(0, (sum, item) => sum + item.maxPoints),
            ],
            'task',
            task,
          );
        }
        for (final (i, item) in analysis.items.indexed) {
          aggregate(itemFields(i), 'item', item);
        }
      } else {
        // Shuffle before numbering to avoid leaking alphabetical roster order.
        final shuffled = List.of(analysis.studentIds)..shuffle(Random.secure());
        final calculator = analysis.snapshot.calculator;
        for (final id in shuffled) {
          response++;
          final scores = analysis.snapshot.scoresOf(id);
          final result = calculator.compute(scores);
          for (final (i, item) in items.indexed) {
            row([
              ...itemFields(i),
              response,
              scores[item.id],
              result.complete ? result.total : null,
              result.maxPoints,
              result.complete ? 1 : 0,
            ]);
          }
        }
      }
    }
    return out.toString();
  }
}
