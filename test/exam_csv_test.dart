import 'package:classi/core/database/app_database.dart';
import 'package:classi/features/exams/data/exam_repository.dart';
import 'package:classi/features/exams/domain/exam_csv.dart';
import 'package:classi/features/exams/domain/exam_structure.dart';
import 'package:classi/features/exams/domain/grade_scheme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final date = DateTime(2026, 1, 1);
  const privateText = '=PRIVATE,\nsecret';
  ExamParticipant participant(int id, String status, {int? paper}) =>
      ExamParticipant(
        id: id,
        examId: 9100,
        studentId: id,
        status: status,
        assignedVariantId: paper,
        gradeOverride: privateText,
        note: privateText,
        overrideReason: privateText,
        makeupPending: false,
        createdAt: date,
        updatedAt: date,
      );
  ExamItem item(
    int id,
    ExpectationKind kind,
    double max, {
    String task = '1',
  }) => ExamItem(
    id: id,
    matchKey: privateText,
    task: task,
    kind: kind,
    maxPoints: max,
    label: privateText,
    description: privateText,
    part: privateText,
    groupKey: privateText,
  );
  ExamSnapshot paper(
    int id,
    List<ExamItem> items,
    Map<int, Map<int, double>> scores,
    Map<int, ExamParticipant> participants,
  ) => ExamSnapshot(
    exam: Exam(
      id: id,
      groupId: 9000,
      title: privateText,
      date: date,
      categoryId: privateText,
      categoryName: privateText,
      source: 'manual',
      gradeSchemeJson: '{}',
      structureJson: '{}',
      createdAt: date,
      updatedAt: date,
    ),
    items: items,
    meta: const ExamStructureMeta(
      electiveGroups: [
        ElectiveGroupInfo(id: privateText, label: privateText, countedTasks: 1),
      ],
    ),
    scheme: const GradeScheme(thresholds: []),
    scores: scores,
    participants: participants,
  );
  final papers = ExamPapers([
    paper(
      9100,
      [
        item(9200, ExpectationKind.regular, 2, task: privateText),
        item(9201, ExpectationKind.regular, 3, task: privateText),
        item(9202, ExpectationKind.alternative, 0),
        item(9203, ExpectationKind.elective, 4),
        item(9204, ExpectationKind.elective, 4, task: '2'),
      ],
      {
        9300: {9200: 0, 9201: 1.5, 9203: 3},
        9301: {9200: 2},
        for (final id in [9302, 9303, 9304, 9305]) id: {9200: 2},
      },
      {
        9300: participant(9300, 'present'),
        9302: participant(9302, 'absent'),
        9303: participant(9303, 'excused'),
        9304: participant(9304, 'absent', paper: 9101),
      },
    ),
    paper(
      9101,
      [item(9250, ExpectationKind.regular, 10)],
      {
        9304: {9250: 7},
      },
      {},
    ),
  ]);
  const roster = [9300, 9301, 9302, 9303, 9304, 9306];

  test('summary weights only entered scores and separates variants', () {
    final csv = ExamCsv(papers, roster).encode(ExamCsvFormat.summary);
    expect(csv, contains('1,1,regular,,5,task,2,3.5,7,50.0000,50.0000\r\n'));
    expect(csv, contains('1,1,regular,1,2,item,2,2,4,50.0000,50.0000\r\n'));
    expect(csv, contains('1,2,elective,,4,task,1,3,4,75.0000,25.0000\r\n'));
    expect(csv, contains('1,3,elective,,4,task,0,0,0,,\r\n'));
    expect(csv, contains('2,1,regular,,10,task,1,7,10,70.0000,30.0000\r\n'));
  });
  test(
    'response numbers link items while blank, zero and provisional scores remain distinct',
    () {
      final csv = ExamCsv(
        papers,
        roster,
        paperId: 9100,
      ).encode(ExamCsvFormat.responses);
      final rows = csv
          .trim()
          .split('\r\n')
          .skip(1)
          .map((line) => line.split(','))
          .toList();
      expect(rows, hasLength(8));
      expect(rows.map((r) => r[5]).toSet(), {'1', '2'});
      final complete = rows.where((r) => r.last == '1').toList();
      expect(complete.map((r) => r[6]), ['0', '1.5', '3', '']);
      expect(complete.map((r) => r[5]).toSet(), hasLength(1));
      expect(complete.every((r) => r[7] == '4.5' && r[8] == '9'), isTrue);
      final partial = rows.where((r) => r.last == '0');
      expect(partial.map((r) => r[6]), ['2', '', '', '']);
      expect(partial.every((r) => r[7].isEmpty), isTrue);
      expect(
        ExamCsv(papers, roster, paperId: 9101).encode(ExamCsvFormat.responses),
        endsWith('2,1,regular,1,10,1,7,7,10,1\r\n'),
      );
    },
  );
  test(
    'no database IDs, arbitrary text, grades, notes or unscored alternatives',
    () {
      for (final format in ExamCsvFormat.values) {
        final csv = ExamCsv(papers, roster).encode(format);
        expect(
          csv,
          isNot(matches(RegExp(r'PRIVATE|secret|alternative|9[0-3]\d\d|='))),
        );
        final lines = csv.trim().split('\r\n');
        expect(
          lines.map((line) => line.split(',').length).toSet(),
          hasLength(1),
        );
      }
      expect(ExamCsv(papers, [9302, 9303, 9306]).isEmpty, isTrue);
    },
  );

  test(
    'raw scores retain partial marks, missing items and separate variant columns',
    () {
      final lines = ExamCsv(
        papers,
        roster,
      ).encode(ExamCsvFormat.raw).trim().split('\r\n');
      expect(lines.first, 'paper,P1_I1,P1_I2,P1_I3,P1_I4,P2_I1');
      expect(
        lines.skip(1),
        unorderedEquals(['1,0,1.5,3,,', '1,2,,,,', '2,,,,,7']),
      );
      expect(
        ExamCsv(papers, roster, paperId: 9101).encode(ExamCsvFormat.raw),
        'paper,P2_I1\r\n2,7\r\n',
      );
    },
  );
}
