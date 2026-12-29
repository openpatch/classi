import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math';

import 'package:sqlite3/sqlite3.dart' as sqlite3;

import '../database/encrypted_database_file.dart';

typedef _Row = Map<String, Object?>;

/// Which version of an entry survives a [MergeConflict].
enum MergeSide { thisDevice, server }

enum MergeConflictKind {
  /// Both devices changed the same entry in different ways.
  edited,

  /// Deleted here, while the server's version of it (or of something that
  /// belongs to it, such as a grade of a deleted student) was changed.
  deletedHere,

  /// Deleted on the server, while it was changed here.
  deletedOnServer,
}

/// One field two versions of an entry disagree on, as stored.
class MergeFieldDifference {
  const MergeFieldDifference({
    required this.column,
    required this.thisDevice,
    required this.server,
  });

  final String column;
  final Object? thisDevice;
  final Object? server;
}

/// An entry the merge will not decide on its own.
class MergeConflict {
  const MergeConflict({
    required this.key,
    required this.tableName,
    required this.kind,
    required this.label,
    this.date,
    this.fields = const [],
  });

  /// Identifies the entry across repeated merges, for passing back a choice.
  final String key;
  final String tableName;
  final MergeConflictKind kind;

  /// What a teacher would call the entry: a student, a group, a title.
  final String label;

  /// The day the entry belongs to, if it has one.
  final DateTime? date;

  /// What differs. Empty for deletions.
  final List<MergeFieldDifference> fields;

  @override
  String toString() => '$key: ${kind.name}';
}

class MergeResult {
  const MergeResult({
    required this.applied,
    this.conflicts = const [],
    this.changedLocally = false,
    this.differsFromServer = false,
    this.movedIds = const {},
  });

  /// Whether the merged library was written. `false` exactly when
  /// [conflicts] still needs decisions; nothing was touched then.
  final bool applied;

  final List<MergeConflict> conflicts;

  /// Whether the merge changed anything in this device's library.
  final bool changedLocally;

  /// Whether the result holds changes the server does not have yet.
  final bool differsFromServer;

  /// New primary keys per table for rows both devices had created under the
  /// same number: `{table: {old id: new id}}`.
  final Map<String, Map<int, int>> movedIds;
}

/// Thrown when the snapshots were not written at the same schema version.
/// Merging across versions would write rows shaped for one schema into
/// another, so the merge refuses to start.
class MergeSchemaMismatch implements Exception {
  const MergeSchemaMismatch({
    required this.baseVersion,
    required this.localVersion,
    required this.remoteVersion,
  });

  final int baseVersion;
  final int localVersion;
  final int remoteVersion;

  @override
  String toString() =>
      'MergeSchemaMismatch: base v$baseVersion, local v$localVersion, '
      'remote v$remoteVersion';
}

/// Combines the changes two devices made to a library since the last state
/// they had in common (the base).
///
/// Primary keys alone do not identify a row: both devices hand out the next
/// free number, so the same id can mean two different entries. The base
/// settles it. A row whose id is in the base is the same entry everywhere,
/// because `AUTOINCREMENT` never reuses a number. Any other row was created
/// since, independently on each device. Rows the server already has keep
/// their ids — other devices know them by those — and rows only this device
/// has move to a free number when theirs is taken.
///
/// An entry changed on one side only is taken from that side. An entry
/// changed on both sides is never decided by timestamp: it is reported as a
/// [MergeConflict], and nothing is written until every one has a choice.
class MergeService {
  /// Tables to merge, parents before children. A table missing here would
  /// silently keep this device's rows, so a test holds it against the schema.
  static const List<String> tableNames = [
    'school_years_table',
    'groups_table',
    'timeframes_table',
    'students_table',
    'exams_table',
    'exam_expectations_table',
    'exam_participants_table',
    'exam_scores_table',
    'sessions_table',
    'grade_entries_table',
    'attendance_logs_table',
    'homework_logs_table',
    'material_logs_table',
    'lesson_slots_table',
    'lesson_reviews_table',
    'lesson_resources_table',
    'lists_table',
    'list_items_table',
    'notes_table',
    'seating_plans_table',
    'seating_plan_positions_table',
    'student_relations_table',
    'timeframe_grades_table',
    'attachments_table',
  ];

  /// Columns that identify an entry besides its id, so that two devices
  /// creating "the same" one (one lesson imported from WebUntis twice) end up
  /// with one row. Mostly the schema's unique keys; the three logs have none
  /// but hold one row per student and lesson. A row with an empty key column
  /// has no key.
  static const Map<String, List<String>> _keys = {
    'students_table': ['group_id', 'webuntis_student_id'],
    'exam_expectations_table': ['exam_id', 'match_key'],
    'exam_participants_table': ['exam_id', 'student_id'],
    'exam_scores_table': ['expectation_id', 'student_id'],
    'sessions_table': ['group_id', 'date', 'category_id', 'period_start'],
    'grade_entries_table': ['exam_id', 'student_id'],
    'attendance_logs_table': ['student_id', 'date', 'period_start'],
    'homework_logs_table': ['student_id', 'date', 'period_start'],
    'material_logs_table': ['student_id', 'date', 'period_start'],
    'lesson_slots_table': ['group_id', 'weekday', 'period_start'],
    'lesson_reviews_table': ['group_id', 'date', 'period_start'],
    'seating_plan_positions_table': ['seating_plan_id', 'student_id'],
    'student_relations_table': ['student_a_id', 'student_b_id'],
    'timeframe_grades_table': ['timeframe_id', 'student_id'],
  };

  /// JSON columns holding a list of student ids.
  static const Set<String> _studentListColumns = {'student_ids_json'};

  /// Bookkeeping the app writes by itself; no reason to call a row changed.
  static const Set<String> _bookkeeping = {
    'id',
    'created_at',
    'updated_at',
    'touched_at',
  };

  /// Merges [remotePath] into [localPath], which may be open elsewhere: the
  /// merge reads and writes it in one immediate transaction.
  ///
  /// Each snapshot has its own SQLCipher key; pass `null` for a plaintext
  /// file (test fixtures only).
  Future<MergeResult> merge({
    required String basePath,
    required String localPath,
    required String remotePath,
    required String? baseKey,
    required String? localKey,
    required String? remoteKey,
    Map<String, MergeSide> choices = const {},
  }) async {
    final opened = <sqlite3.Database>[];
    sqlite3.Database open(String path, String? key) {
      final database = openLibraryDatabaseFile(path, databaseKey: key);
      opened.add(database);
      return database;
    }

    try {
      final base = open(basePath, baseKey);
      final local = open(localPath, localKey);
      final remote = open(remotePath, remoteKey);
      local.execute('PRAGMA busy_timeout = 5000');
      _requireMatchingSchemas(base: base, local: local, remote: remote);

      // Whole rows are swapped below; cascades must not fire in between.
      // The result is checked as a whole before it is committed.
      local.execute('PRAGMA foreign_keys = OFF');
      local.execute('BEGIN IMMEDIATE');
      try {
        final merge = _Merge(
          base: base,
          local: local,
          remote: remote,
          choices: choices,
        );
        final result = merge.run();
        local.execute(result.applied ? 'COMMIT' : 'ROLLBACK');
        developer.log(
          'merge: applied=${result.applied} '
          'changedLocally=${result.changedLocally} '
          'differsFromServer=${result.differsFromServer} '
          'conflicts=${result.conflicts.length}',
          name: 'classi.merge',
        );
        return result;
      } on Object {
        local.execute('ROLLBACK');
        rethrow;
      }
    } finally {
      for (final database in opened) {
        database.close();
      }
    }
  }

  /// Whether [localPath] holds anything that differs from [basePath].
  Future<bool> hasChanges({
    required String basePath,
    required String localPath,
    required String? baseKey,
    required String? localKey,
  }) async {
    final base = openLibraryDatabaseFile(basePath, databaseKey: baseKey);
    try {
      final local = openLibraryDatabaseFile(localPath, databaseKey: localKey);
      try {
        local.execute('PRAGMA busy_timeout = 5000');
        if (_schemaVersionOf(base) != _schemaVersionOf(local)) return true;
        for (final name in tableNames) {
          if (!_tableExists(local, name) || !_tableExists(base, name)) continue;
          final before = _loadRows(base, name);
          final now = _loadRows(local, name);
          if (before.length != now.length) return true;
          for (final MapEntry(key: id, value: row) in now.entries) {
            final old = before[id];
            if (old == null || !_sameContent(old, row)) return true;
          }
        }
        return false;
      } finally {
        local.close();
      }
    } finally {
      base.close();
    }
  }

  static void _requireMatchingSchemas({
    required sqlite3.Database base,
    required sqlite3.Database local,
    required sqlite3.Database remote,
  }) {
    final localVersion = _schemaVersionOf(local);
    final baseVersion = _schemaVersionOf(base);
    final remoteVersion = _schemaVersionOf(remote);
    if (baseVersion != localVersion || remoteVersion != localVersion) {
      throw MergeSchemaMismatch(
        baseVersion: baseVersion,
        localVersion: localVersion,
        remoteVersion: remoteVersion,
      );
    }
  }

  static int _schemaVersionOf(sqlite3.Database db) =>
      db.select('PRAGMA user_version').first.values.first as int? ?? 0;

  static bool _tableExists(sqlite3.Database db, String name) => db.select(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
    [name],
  ).isNotEmpty;

  static Map<int, _Row> _loadRows(sqlite3.Database db, String name) => {
    for (final row in db.select('SELECT * FROM $name ORDER BY id'))
      row['id'] as int: Map<String, Object?>.of(row),
  };

  static bool _sameContent(_Row a, _Row b) =>
      a.keys.every((c) => _bookkeeping.contains(c) || a[c] == b[c]);
}

class _ForeignKey {
  const _ForeignKey(this.column, this.parent, {required this.cascades});

  final String column;
  final String parent;

  /// Whether the row goes when its parent does; otherwise the reference is
  /// cleared.
  final bool cascades;
}

class _Table {
  _Table({
    required this.name,
    required this.foreignKeys,
    required this.base,
    required this.localRaw,
    required this.remote,
  });

  final String name;
  final List<_ForeignKey> foreignKeys;
  final Map<int, _Row> base;
  final Map<int, _Row> localRaw;
  final Map<int, _Row> remote;

  /// This device's id to the id in the merged library.
  final Map<int, int> ids = {};

  /// This device's rows as they read in the merged library.
  final Map<int, _Row> local = {};

  /// The common version of an entry, by merged id.
  final Map<int, _Row> common = {};

  final Set<int> changedHere = {};
  final Set<int> changedOnServer = {};
  final Map<int, _Row> merged = {};

  bool deletedOnServer(int id) =>
      local.containsKey(id) &&
      common.containsKey(id) &&
      !remote.containsKey(id);

  bool deletedHere(int id) =>
      remote.containsKey(id) &&
      common.containsKey(id) &&
      !local.containsKey(id);
}

class _Merge {
  _Merge({
    required sqlite3.Database base,
    required this.local,
    required sqlite3.Database remote,
    required this.choices,
  }) : _remote = remote {
    for (final name in MergeService.tableNames) {
      if (![
        base,
        local,
        remote,
      ].every((db) => MergeService._tableExists(db, name))) {
        continue;
      }
      tables[name] = _Table(
        name: name,
        foreignKeys: [
          for (final row in local.select('PRAGMA foreign_key_list($name)'))
            _ForeignKey(
              row['from'] as String,
              row['table'] as String,
              cascades: row['on_delete'] != 'SET NULL',
            ),
        ],
        base: MergeService._loadRows(base, name),
        localRaw: MergeService._loadRows(local, name),
        remote: MergeService._loadRows(remote, name),
      );
    }
  }

  final sqlite3.Database local;
  final sqlite3.Database _remote;
  final Map<String, MergeSide> choices;
  final Map<String, _Table> tables = {};
  final List<MergeConflict> _conflicts = [];

  MergeResult run() {
    for (final table in tables.values) {
      _matchRows(table);
    }
    _findContestedDeletions();
    for (final table in tables.values) {
      _mergeRows(table);
    }
    if (_conflicts.isNotEmpty) {
      return MergeResult(applied: false, conflicts: _conflicts);
    }
    _settleReferences();

    var differsFromServer = false;
    for (final table in tables.values) {
      differsFromServer |=
          table.merged.length != table.remote.length ||
          table.merged.entries.any((entry) {
            final remote = table.remote[entry.key];
            return remote == null ||
                !MergeService._sameContent(remote, entry.value);
          });
    }
    final changedLocally = _write();
    return MergeResult(
      applied: true,
      changedLocally: changedLocally,
      differsFromServer: differsFromServer,
      movedIds: {
        for (final table in tables.values)
          if (table.ids.entries.any((e) => e.key != e.value))
            table.name: {
              for (final MapEntry(:key, :value) in table.ids.entries)
                if (key != value) key: value,
            },
      },
    );
  }

  // --- Which rows are the same entry -----------------------------------

  void _matchRows(_Table table) {
    final remoteByKey = <String, int>{};
    for (final MapEntry(key: id, value: row) in table.remote.entries) {
      final key = _keyOf(table.name, row);
      if (key != null) remoteByKey.putIfAbsent(key, () => id);
    }

    final taken = <int>{};
    for (final id in table.localRaw.keys) {
      if (table.base.containsKey(id) && table.remote.containsKey(id)) {
        table.ids[id] = id;
        taken.add(id);
      }
    }

    var nextId = [
      _sequenceOf(local, table.name),
      _sequenceOf(_remote, table.name),
      ...table.localRaw.keys,
      ...table.remote.keys,
    ].fold(0, max);
    final remoteSequence = [
      _sequenceOf(_remote, table.name),
      ...table.remote.keys,
    ].fold(0, max);

    // Exams point at their own table; the ones pointed at come first.
    final ownReference = table.foreignKeys
        .where((fk) => fk.parent == table.name)
        .firstOrNull;
    final open = [
      for (final id in table.localRaw.keys)
        if (!table.ids.containsKey(id)) id,
    ];
    final ordered = ownReference == null
        ? open
        : [
            ...open.where(
              (id) => table.localRaw[id]![ownReference.column] == null,
            ),
            ...open.where(
              (id) => table.localRaw[id]![ownReference.column] != null,
            ),
          ];
    for (final id in ordered) {
      final key = _keyOf(table.name, _translate(table, table.localRaw[id]!));
      final match = key == null ? null : remoteByKey[key];
      if (match != null && taken.add(match)) {
        table.ids[id] = match;
      } else if (table.base.containsKey(id) || id > remoteSequence) {
        table.ids[id] = id;
      } else {
        table.ids[id] = ++nextId;
      }
    }

    for (final MapEntry(key: id, value: row) in table.localRaw.entries) {
      final merged = table.ids[id]!;
      table.local[merged] = _translate(table, row)..['id'] = merged;
      final common = table.base[id];
      if (common != null) table.common[merged] = common;
    }
    for (final id in table.remote.keys) {
      final common = table.base[id];
      if (common != null) table.common[id] = common;
    }
    _matchReplacedRows(table);

    // Compared as stored on each side: a parent that merely got another
    // number is not an edit.
    for (final MapEntry(key: id, value: merged) in table.ids.entries) {
      final common = table.common[merged];
      if (common == null ||
          !MergeService._sameContent(common, table.localRaw[id]!)) {
        table.changedHere.add(merged);
      }
    }
    for (final MapEntry(key: id, value: row) in table.remote.entries) {
      final common = table.common[id];
      if (common == null || !MergeService._sameContent(common, row)) {
        table.changedOnServer.add(id);
      }
    }
  }

  /// Some screens save by deleting a row and inserting it again. Such a row
  /// has a new id but the same key, and still counts as the old entry.
  void _matchReplacedRows(_Table table) {
    final gone = <String, _Row>{};
    for (final MapEntry(key: id, value: row) in table.base.entries) {
      if (table.localRaw.containsKey(id) || table.remote.containsKey(id)) {
        continue;
      }
      final key = _keyOf(table.name, row);
      if (key != null) gone[key] = row;
    }
    if (gone.isEmpty) return;
    for (final rows in [table.local, table.remote]) {
      for (final MapEntry(key: id, value: row) in rows.entries) {
        if (table.common.containsKey(id)) continue;
        // Only where both sides have it: with one side missing, treating it
        // as an old entry would read as a deletion on the other.
        if (!table.local.containsKey(id) || !table.remote.containsKey(id)) {
          continue;
        }
        final common = gone[_keyOf(table.name, row)];
        if (common != null) table.common[id] = common;
      }
    }
  }

  static String? _keyOf(String tableName, _Row row) {
    final columns = MergeService._keys[tableName];
    if (columns == null) return null;
    final values = [for (final column in columns) row[column]];
    if (values.contains(null)) return null;
    return jsonEncode(values);
  }

  /// [row] with every reference pointing at merged ids.
  _Row _translate(_Table table, _Row row) {
    final result = Map<String, Object?>.of(row);
    for (final fk in table.foreignKeys) {
      final parent = result[fk.column];
      if (parent is int) {
        result[fk.column] = tables[fk.parent]?.ids[parent] ?? parent;
      }
    }
    if (table.name == 'student_relations_table') {
      // Stored with the lower id first.
      final pair = [
        result['student_a_id']! as int,
        result['student_b_id']! as int,
      ]..sort();
      result['student_a_id'] = pair.first;
      result['student_b_id'] = pair.last;
    }
    final students = tables['students_table']?.ids ?? const <int, int>{};
    for (final column in MergeService._studentListColumns) {
      final raw = result[column];
      if (raw is! String) continue;
      try {
        final ids = jsonDecode(raw);
        if (ids is! List) continue;
        if (!ids.any((id) => id is int && (students[id] ?? id) != id)) continue;
        result[column] = jsonEncode([
          for (final id in ids) id is int ? students[id] ?? id : id,
        ]);
      } on FormatException {
        continue;
      }
    }
    return result;
  }

  static int _sequenceOf(sqlite3.Database db, String tableName) {
    if (!MergeService._tableExists(db, 'sqlite_sequence')) return 0;
    final rows = db.select('SELECT seq FROM sqlite_sequence WHERE name = ?', [
      tableName,
    ]);
    return rows.isEmpty ? 0 : rows.first['seq'] as int? ?? 0;
  }

  // --- Deleted on one side, changed on the other ------------------------

  /// Deletions someone else's changes hang on, by conflict key.
  final Set<String> _contested = {};
  final Map<String, Set<String>> _rootsHere = {};
  final Map<String, Set<String>> _rootsOnServer = {};

  static String _entryKey(String tableName, int id) => '$tableName#$id';

  /// The deleted entries that take row [id] with them: itself, or whatever
  /// it belongs to that was deleted along with it. Only the topmost ones, so
  /// a deleted student is one question and not one per grade.
  Set<String> _deletedRoots(_Table table, int id, {required bool onServer}) {
    final memo = onServer ? _rootsOnServer : _rootsHere;
    final key = _entryKey(table.name, id);
    final known = memo[key];
    if (known != null) return known;
    final row = onServer ? table.local[id] : table.remote[id];
    if (row == null) return const {};
    final roots = <String>{};
    for (final fk in table.foreignKeys) {
      final parentId = row[fk.column];
      final parent = tables[fk.parent];
      if (!fk.cascades || parentId is! int || parent == null) continue;
      roots.addAll(_deletedRoots(parent, parentId, onServer: onServer));
    }
    final deleted = onServer
        ? table.deletedOnServer(id)
        : table.deletedHere(id);
    if (roots.isEmpty && deleted) roots.add(key);
    return memo[key] = roots;
  }

  void _findContestedDeletions() {
    for (final onServer in [true, false]) {
      final contested = <String>{};
      for (final table in tables.values) {
        final touched = onServer ? table.changedHere : table.changedOnServer;
        for (final id in touched) {
          contested.addAll(_deletedRoots(table, id, onServer: onServer));
        }
      }
      for (final key in contested) {
        if (!_contested.add(key) || choices.containsKey(key)) continue;
        final [tableName, id] = key.split('#');
        final table = tables[tableName]!;
        final row = (onServer ? table.local : table.remote)[int.parse(id)]!;
        _conflicts.add(
          _conflict(
            key: key,
            table: table,
            row: row,
            fromServer: !onServer,
            kind: onServer
                ? MergeConflictKind.deletedOnServer
                : MergeConflictKind.deletedHere,
          ),
        );
      }
    }
  }

  // --- Putting the result together --------------------------------------

  void _mergeRows(_Table table) {
    for (final id in {...table.remote.keys, ...table.local.keys}) {
      final here = table.local[id];
      final server = table.remote[id];
      if (here != null && server != null) {
        final row = _mergeRow(table, id, here, server);
        if (row != null) table.merged[id] = row;
        continue;
      }

      final onServer = server == null;
      final roots = _deletedRoots(table, id, onServer: onServer);
      final keeper = onServer ? MergeSide.thisDevice : MergeSide.server;
      if (roots.every((r) => _contested.contains(r) && choices[r] == keeper)) {
        table.merged[id] = (here ?? server)!;
      }
    }
  }

  /// `null` when the choice is still open.
  _Row? _mergeRow(_Table table, int id, _Row here, _Row server) {
    _Row take(_Row row) => {
      ...row,
      for (final column in ['updated_at', 'touched_at'])
        if (row.containsKey(column))
          column: _later(here[column], server[column]),
    };
    // Dates of the losing side must not make a row look newer than it is,
    // so only equal rows combine them.
    if (MergeService._sameContent(server, here)) return take(server);
    final changedHere = table.changedHere.contains(id);
    if (!changedHere) return server;
    if (!table.changedOnServer.contains(id)) return here;

    final different = [
      for (final column in server.keys)
        if (!MergeService._bookkeeping.contains(column) &&
            server[column] != here[column])
          column,
    ];
    bool empty(Object? value) => value == null || value == '';
    if (table.common[id] == null &&
        different.every((c) => empty(here[c]) || empty(server[c]))) {
      // The same lesson, created on both devices and filled in on one.
      return {
        ...take(server),
        for (final c in different) c: empty(server[c]) ? here[c] : server[c],
      };
    }

    final key = _entryKey(table.name, id);
    switch (choices[key]) {
      case MergeSide.thisDevice:
        return here;
      case MergeSide.server:
        return server;
      case null:
        _conflicts.add(
          _conflict(
            key: key,
            table: table,
            row: here,
            fromServer: false,
            kind: MergeConflictKind.edited,
            fields: [
              for (final column in different)
                MergeFieldDifference(
                  column: column,
                  thisDevice: here[column],
                  server: server[column],
                ),
            ],
          ),
        );
        return null;
    }
  }

  static Object? _later(Object? a, Object? b) => switch ((a, b)) {
    (final int a, final int b) => max(a, b),
    _ => a ?? b,
  };

  /// Clears references to entries that are gone, the way the schema's
  /// `ON DELETE SET NULL` would have.
  void _settleReferences() {
    for (final table in tables.values) {
      for (final fk in table.foreignKeys) {
        final parent = tables[fk.parent];
        if (fk.cascades || parent == null) continue;
        for (final MapEntry(key: id, value: row) in table.merged.entries) {
          final parentId = row[fk.column];
          if (parentId is int && !parent.merged.containsKey(parentId)) {
            table.merged[id] = {...row, fk.column: null};
          }
        }
      }
    }
  }

  /// Writes the rows that differ. Deletes come first, so that a row moving
  /// to another id does not collide with its old self on a unique key.
  bool _write() {
    final brokenBefore = _brokenReferences(local) + _brokenReferences(_remote);
    var changed = false;
    for (final table in tables.values) {
      _raiseSequence(table);
      bool same(_Row a, _Row? b) =>
          b != null && a.keys.every((column) => a[column] == b[column]);
      final delete = [
        for (final MapEntry(key: id, value: row) in table.localRaw.entries)
          if (!same(row, table.merged[id])) id,
      ];
      final insert = [
        for (final MapEntry(key: id, value: row) in table.merged.entries)
          if (!same(row, table.localRaw[id])) row,
      ];
      if (delete.isEmpty && insert.isEmpty) continue;
      changed = true;

      final deletion = local.prepare('DELETE FROM ${table.name} WHERE id = ?');
      for (final id in delete) {
        deletion.execute([id]);
      }
      deletion.close();
      if (insert.isNotEmpty) {
        final columns = insert.first.keys.toList();
        final insertion = local.prepare(
          'INSERT INTO ${table.name} (${columns.map((c) => '"$c"').join(', ')}) '
          'VALUES (${List.filled(columns.length, '?').join(', ')})',
        );
        for (final row in insert) {
          insertion.execute([for (final column in columns) row[column]]);
        }
        insertion.close();
      }
    }
    if (_brokenReferences(local) > brokenBefore) {
      throw StateError('The merged library would hold broken references.');
    }
    return changed;
  }

  static int _brokenReferences(sqlite3.Database db) =>
      db.select('PRAGMA foreign_key_check').length;

  /// Keeps numbers handed out on either device from being used again.
  void _raiseSequence(_Table table) {
    if (!MergeService._tableExists(local, 'sqlite_sequence')) return;
    final sequence = max(
      _sequenceOf(local, table.name),
      _sequenceOf(_remote, table.name),
    );
    local.execute('UPDATE sqlite_sequence SET seq = ? WHERE name = ?', [
      sequence,
      table.name,
    ]);
  }

  // --- Describing a conflict --------------------------------------------

  MergeConflict _conflict({
    required String key,
    required _Table table,
    required _Row row,
    required bool fromServer,
    required MergeConflictKind kind,
    List<MergeFieldDifference> fields = const [],
  }) {
    final seconds = row['date'] ?? row['lesson_date'];
    return MergeConflict(
      key: key,
      tableName: table.name,
      kind: kind,
      label: _label(table, row, fromServer: fromServer),
      date: seconds is int
          ? DateTime.fromMillisecondsSinceEpoch(seconds * 1000)
          : null,
      fields: fields,
    );
  }

  String _label(_Table table, _Row row, {required bool fromServer}) {
    String? own(_Row row) {
      if (row['last_name'] != null) {
        return '${row['first_name']} ${row['last_name']}';
      }
      for (final column in ['title', 'name', 'label', 'description', 'body']) {
        final value = row[column];
        if (value is String && value.trim().isNotEmpty) {
          final line = value.trim().split('\n').first;
          return line.length > 60 ? '${line.substring(0, 60)}…' : line;
        }
      }
      return null;
    }

    final parts = <String>[];
    for (final column in [
      'group_id',
      'student_id',
      'student_a_id',
      'student_b_id',
      'exam_id',
      'list_id',
    ]) {
      final fk = table.foreignKeys.where((f) => f.column == column).firstOrNull;
      final parent = tables[fk?.parent];
      final id = row[column];
      if (parent == null || id is! int) continue;
      final parentRow =
          (fromServer ? parent.remote : parent.local)[id] ??
          parent.local[id] ??
          parent.remote[id];
      if (parentRow != null) parts.add(own(parentRow) ?? '');
    }
    parts.add(own(row) ?? '');
    return parts.where((part) => part.isNotEmpty).join(' · ');
  }
}
