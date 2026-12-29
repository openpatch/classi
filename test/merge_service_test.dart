import 'dart:io';
import 'dart:math';

import 'package:classi/core/database/app_database.dart';
import 'package:classi/core/sync/merge_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

/// 12 January 2027, as the database stores it.
final _day = DateTime(2027, 1, 12).millisecondsSinceEpoch ~/ 1000;

void main() {
  late Directory temp;
  late String empty;

  // One library with the real schema, copied for every test.
  setUpAll(() async {
    temp = await Directory.systemTemp.createTemp('merge-test');
    empty = '${temp.path}/empty.db';
    final database = AppDatabase.test(NativeDatabase(File(empty)));
    await database.customSelect('SELECT 1').get();
    await database.close();
  });
  tearDownAll(() => temp.delete(recursive: true));

  var run = 0;
  late String basePath;
  late String localPath;
  late String remotePath;

  /// The state both devices had in common, then what each did on its own.
  void given({
    required List<String> common,
    List<String> here = const [],
    List<String> server = const [],
  }) {
    final directory = Directory('${temp.path}/${run++}')..createSync();
    basePath = '${directory.path}/base.db';
    localPath = '${directory.path}/local.db';
    remotePath = '${directory.path}/remote.db';
    void execute(String path, List<String> statements) {
      final db = sqlite3.sqlite3.open(path);
      db.execute('PRAGMA foreign_keys = ON');
      statements.forEach(db.execute);
      db.close();
    }

    File(empty).copySync(basePath);
    execute(basePath, common);
    for (final (path, statements) in [
      (localPath, here),
      (remotePath, server),
    ]) {
      File(basePath).copySync(path);
      execute(path, statements);
    }
  }

  Future<MergeResult> merge([Map<String, MergeSide> choices = const {}]) =>
      MergeService().merge(
        basePath: basePath,
        localPath: localPath,
        remotePath: remotePath,
        baseKey: null,
        localKey: null,
        remoteKey: null,
        choices: choices,
      );

  List<Map<String, Object?>> query(String sql, [String? path]) {
    final db = sqlite3.sqlite3.open(path ?? localPath);
    try {
      return [for (final row in db.select(sql)) Map<String, Object?>.of(row)];
    } finally {
      db.close();
    }
  }

  String addGroup(int id, String name) =>
      "INSERT INTO groups_table (id, name) VALUES ($id, '$name')";
  String student(int id, String name) =>
      'INSERT INTO students_table (id, first_name, last_name, group_id) '
      "VALUES ($id, '$name', 'X', 1)";
  String grade(int id, int student, String value) =>
      'INSERT INTO grade_entries_table '
      '(id, student_id, date, session_label, value) '
      "VALUES ($id, $student, $_day, '', '$value')";
  String session(int id, String label, {String? topic}) =>
      'INSERT INTO sessions_table '
      '(id, group_id, date, label, description, period_start, period_end) '
      "VALUES ($id, 1, $_day, '$label', "
      "${topic == null ? 'NULL' : "'$topic'"}, 1, 2)";

  final school = [addGroup(1, '7f'), student(1, 'Anna'), student(2, 'Ben')];

  test('every table of the schema is merged', () async {
    final database = AppDatabase.test(NativeDatabase.memory());
    addTearDown(database.close);
    expect(
      MergeService.tableNames.toSet(),
      database.allTables.map((table) => table.actualTableName).toSet(),
    );
  });

  test('parents are merged before their children', () {
    given(common: []);
    for (final (index, name) in MergeService.tableNames.indexed) {
      for (final row in query('PRAGMA foreign_key_list($name)')) {
        expect(
          MergeService.tableNames.indexOf(row['table']! as String),
          lessThanOrEqualTo(index),
          reason: name,
        );
      }
    }
  });

  test('a review here and a grade there both survive', () async {
    given(
      common: school,
      here: [
        'INSERT INTO lesson_reviews_table (group_id, date, rating) '
            "VALUES (1, $_day, 'good')",
      ],
      server: [grade(1, 1, '2')],
    );

    final result = await merge();

    expect(result.applied, isTrue);
    expect(result.changedLocally, isTrue);
    expect(result.differsFromServer, isTrue);
    expect(query('SELECT rating FROM lesson_reviews_table'), hasLength(1));
    expect(query('SELECT value FROM grade_entries_table'), hasLength(1));
  });

  test('without changes here the result is the server version', () async {
    given(
      common: [...school, grade(1, 1, '3')],
      server: [
        "UPDATE grade_entries_table SET value = '2' WHERE id = 1",
        'DELETE FROM students_table WHERE id = 2',
      ],
    );

    final result = await merge();

    expect(result.differsFromServer, isFalse);
    expect(query('SELECT value FROM grade_entries_table').single, {
      'value': '2',
    });
    expect(query('SELECT id FROM students_table'), hasLength(1));
  });

  test('two entries under the same number are both kept', () async {
    given(
      common: school,
      here: [student(3, 'Cem'), grade(1, 3, '1')],
      server: [student(3, 'Dana'), grade(1, 3, '5')],
    );

    final result = await merge();

    expect(result.movedIds['students_table'], {3: 4});
    expect(
      query(
        'SELECT first_name, value FROM grade_entries_table g '
        'JOIN students_table s ON s.id = g.student_id ORDER BY s.id',
      ),
      [
        {'first_name': 'Dana', 'value': '5'},
        {'first_name': 'Cem', 'value': '1'},
      ],
    );
  });

  test('student lists in notes follow a student to the new number', () async {
    given(
      common: school,
      here: [
        student(3, 'Cem'),
        "INSERT INTO notes_table (body, student_ids_json) VALUES ('x', '[1,3]')",
      ],
      server: [student(3, 'Dana')],
    );

    await merge();

    expect(
      query('SELECT student_ids_json FROM notes_table').single.values.single,
      '[1,4]',
    );
  });

  test('a variant follows its exam to the new number', () async {
    String exam(int id, String title, [int? parent]) =>
        'INSERT INTO exams_table (id, parent_exam_id, group_id, title, date, '
        'category_id, category_name, grade_scheme_json) '
        "VALUES ($id, $parent, 1, '$title', $_day, 'c', 'C', '{}')";
    given(
      common: school,
      here: [exam(1, 'A'), exam(2, 'A2', 1)],
      server: [exam(1, 'B')],
    );

    await merge();

    expect(
      query(
        'SELECT p.title FROM exams_table e '
        'JOIN exams_table p ON p.id = e.parent_exam_id',
      ).single.values.single,
      'A',
    );
  });

  test('the same lesson created twice becomes one', () async {
    given(
      common: school,
      here: [session(1, 'Mathe', topic: 'Prozentwert')],
      server: [session(1, 'Mathe')],
    );

    final result = await merge();

    expect(result.applied, isTrue);
    expect(query('SELECT description FROM sessions_table'), [
      {'description': 'Prozentwert'},
    ]);
  });

  test('a row replaced by an equal one counts as an edit of it', () async {
    String position(int id, int column) =>
        'INSERT INTO seating_plan_positions_table '
        '(id, seating_plan_id, student_id, col_index) VALUES ($id, 1, 1, $column)';
    given(
      common: [
        ...school,
        "INSERT INTO seating_plans_table (id, group_id, name) VALUES (1, 1, 'P')",
        position(1, 0),
      ],
      // Saving a plan deletes its positions and writes them anew.
      here: ['DELETE FROM seating_plan_positions_table', position(2, 0)],
      server: ['DELETE FROM seating_plan_positions_table', position(3, 4)],
    );

    final result = await merge();

    expect(result.applied, isTrue, reason: '${result.conflicts}');
    expect(query('SELECT col_index FROM seating_plan_positions_table'), [
      {'col_index': 4},
    ]);
  });

  group('a grade changed on both sides', () {
    setUp(
      () => given(
        common: [...school, grade(1, 1, '3')],
        here: [
          "UPDATE grade_entries_table SET value = '2', updated_at = 10 "
              'WHERE id = 1',
          student(3, 'Cem'),
        ],
        server: [
          "UPDATE grade_entries_table SET value = '4', updated_at = 99 "
              'WHERE id = 1',
        ],
      ),
    );

    test('is asked about, and nothing is written meanwhile', () async {
      final before = query('SELECT * FROM grade_entries_table');
      final result = await merge();

      expect(result.applied, isFalse);
      final conflict = result.conflicts.single;
      expect(conflict.kind, MergeConflictKind.edited);
      expect(conflict.label, 'Anna X');
      expect(conflict.date, DateTime(2027, 1, 12));
      expect(conflict.fields.single.column, 'value');
      expect(conflict.fields.single.thisDevice, '2');
      expect(conflict.fields.single.server, '4');
      expect(query('SELECT * FROM grade_entries_table'), before);
    });

    for (final (side, value) in [
      (MergeSide.thisDevice, '2'),
      (MergeSide.server, '4'),
    ]) {
      test('takes the chosen side: ${side.name}', () async {
        final key = (await merge()).conflicts.single.key;
        final result = await merge({key: side});

        expect(result.applied, isTrue);
        expect(
          query('SELECT value FROM grade_entries_table').single['value'],
          value,
        );
        expect(query('SELECT id FROM students_table'), hasLength(3));
      });
    }
  });

  group('a student deleted there and graded here', () {
    setUp(
      () => given(
        common: [...school, grade(1, 1, '3')],
        here: [grade(2, 1, '1')],
        server: ['DELETE FROM students_table WHERE id = 1'],
      ),
    );

    test('is one question about the student', () async {
      final result = await merge();
      expect(result.conflicts.single.kind, MergeConflictKind.deletedOnServer);
      expect(result.conflicts.single.key, 'students_table#1');
      expect(result.conflicts.single.label, '7f · Anna X');
    });

    test('comes back whole when kept', () async {
      final result = await merge({'students_table#1': MergeSide.thisDevice});
      expect(result.applied, isTrue);
      expect(query('SELECT id FROM students_table'), hasLength(2));
      expect(query('SELECT id FROM grade_entries_table'), hasLength(2));
    });

    test('goes with every grade when not', () async {
      final result = await merge({'students_table#1': MergeSide.server});
      expect(result.applied, isTrue);
      expect(result.differsFromServer, isFalse);
      expect(query('SELECT id FROM students_table'), hasLength(1));
      expect(query('SELECT id FROM grade_entries_table'), isEmpty);
    });
  });

  test('a student deleted here and graded there is asked about', () async {
    given(
      common: school,
      here: ['DELETE FROM students_table WHERE id = 1'],
      server: [grade(1, 1, '1')],
    );

    final result = await merge();
    expect(result.conflicts.single.kind, MergeConflictKind.deletedHere);
    expect(result.conflicts.single.label, '7f · Anna X');

    await merge({'students_table#1': MergeSide.server});
    expect(query('SELECT value FROM grade_entries_table'), hasLength(1));
  });

  test('a note outlives the group it was about', () async {
    given(
      common: [addGroup(1, '7f'), addGroup(2, '8b')],
      here: ["INSERT INTO notes_table (body, group_id) VALUES ('x', 2)"],
      server: ['DELETE FROM groups_table WHERE id = 2'],
    );

    final result = await merge();

    expect(result.applied, isTrue);
    expect(query('SELECT group_id FROM notes_table').single['group_id'], null);
  });

  test('a number used and freed on the server is not used again', () async {
    given(
      common: school,
      here: [student(3, 'Cem')],
      server: [student(3, 'Dana'), 'DELETE FROM students_table WHERE id = 3'],
    );

    await merge();

    expect(query("SELECT id FROM students_table WHERE first_name = 'Cem'"), [
      {'id': 4},
    ]);
  });

  test('a merge across schema versions is refused', () async {
    given(common: school);
    sqlite3.sqlite3.open(remotePath)
      ..execute('PRAGMA user_version = 1')
      ..close();
    await expectLater(merge(), throwsA(isA<MergeSchemaMismatch>()));
  });

  test('a failed merge leaves the library untouched', () async {
    given(common: school, server: [addGroup(2, '8b'), student(3, 'Dana')]);
    sqlite3.sqlite3.open(localPath)
      ..execute(
        'CREATE TRIGGER sabotage BEFORE INSERT ON students_table '
        "BEGIN SELECT RAISE(ABORT, 'no'); END",
      )
      ..close();

    await expectLater(merge(), throwsA(isA<sqlite3.SqliteException>()));
    expect(query('SELECT id FROM groups_table'), hasLength(1));
  });

  test('changes since the common state are recognised', () async {
    Future<bool> changed() => MergeService().hasChanges(
      basePath: basePath,
      localPath: localPath,
      baseKey: null,
      localKey: null,
    );
    given(common: school);
    expect(await changed(), isFalse);
    given(
      common: school,
      here: ['UPDATE students_table SET updated_at = updated_at + 5'],
    );
    expect(await changed(), isFalse, reason: 'only a timestamp moved');
    given(common: school, here: [grade(1, 1, '2')]);
    expect(await changed(), isTrue);
  });

  test('random work on two devices is never lost', () async {
    for (var seed = 0; seed < 60; seed++) {
      final random = Random(seed);
      // Every device writes grades only it can have written.
      List<String> work(String device) {
        final statements = <String>[];
        var nextStudent = 5;
        final own = <int>[];
        for (var i = 0; i < 12; i++) {
          final target = own.isEmpty || random.nextBool()
              ? 1 + random.nextInt(4)
              : own[random.nextInt(own.length)];
          switch (random.nextInt(4)) {
            case 0:
              own.add(nextStudent);
              statements.add(student(nextStudent++, '$device$i'));
            case 1:
              // May hit a student deleted above; then it adds nothing.
              statements.add(
                'INSERT INTO grade_entries_table '
                '(student_id, date, session_label, value) '
                "SELECT id, $_day, first_name, '$device$i' "
                'FROM students_table WHERE id = $target',
              );
            case 2:
              statements.add(
                "UPDATE students_table SET origin_note = '$device$i' "
                'WHERE id = $target',
              );
            case 3:
              if (random.nextInt(3) == 0 && target <= 4) {
                statements.add('DELETE FROM students_table WHERE id = $target');
              }
          }
        }
        return statements;
      }

      given(
        common: [
          addGroup(1, '7f'),
          for (var i = 1; i <= 4; i++) student(i, 'S$i'),
        ],
        here: work('A'),
        server: work('B'),
      );
      const grades =
          'SELECT g.value, g.session_label, s.first_name '
          'FROM grade_entries_table g JOIN students_table s '
          'ON s.id = g.student_id';
      final before = [...query(grades), ...query(grades, remotePath)];
      final onServer = query(
        'SELECT id, first_name FROM students_table WHERE id > 4',
        remotePath,
      );

      var result = await merge();
      if (!result.applied) {
        // Keep whatever was changed: nothing may be missing afterwards.
        result = await merge({
          for (final conflict in result.conflicts)
            conflict.key: conflict.kind == MergeConflictKind.deletedHere
                ? MergeSide.server
                : MergeSide.thisDevice,
        });
      }

      expect(result.applied, isTrue, reason: 'seed $seed');
      final after = query(grades);
      expect(after, unorderedEquals(before), reason: 'seed $seed');
      expect(
        after.every((row) => row['session_label'] == row['first_name']),
        isTrue,
        reason: 'seed $seed: a grade moved to another student',
      );
      expect(query('PRAGMA foreign_key_check'), isEmpty);
      final students = query('SELECT id, first_name FROM students_table');
      expect(
        students,
        containsAll(onServer),
        reason: 'seed $seed: the numbers of the server must stay put',
      );

      // The other device picks the result up without a question.
      File(localPath).copySync('$localPath.merged');
      File(remotePath).copySync(basePath);
      File(remotePath).copySync('$localPath.other');
      localPath = '$localPath.other';
      remotePath = localPath.replaceAll('.other', '.merged');
      final followUp = await merge();
      expect(followUp.applied, isTrue, reason: 'seed $seed');
      expect(followUp.differsFromServer, isFalse, reason: 'seed $seed');
      expect(query(grades), unorderedEquals(before));
    }
  });
}
