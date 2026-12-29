import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import '../database/app_database.dart';
import '../database/schema_version_probe.dart';
import '../security/key_service.dart';
import '../storage/database_path_service.dart';
import '../storage/library_backup_service.dart' show isDocumentFileName;
import 'merge_service.dart';
import 'settings_merge.dart';
import 'sync_base_store.dart';

/// Thrown when the server's version cannot be merged at all: written by a
/// newer version of the app, or under another passphrase.
class MergeUnavailableException implements Exception {
  const MergeUnavailableException(this.message);

  final String message;

  @override
  String toString() => 'MergeUnavailableException: $message';
}

/// Works a backup from the server into the library on this device.
class LibrarySyncService {
  const LibrarySyncService({this._bases = const SyncBaseStore()});

  final SyncBaseStore _bases;

  Future<bool> hasBase(String libraryPath, String? revision) async =>
      await _bases.find(libraryPath, revision) != null;

  /// Whether the library differs from the version [revision] the server has.
  /// `true` when that version is not known here.
  Future<bool> hasLocalChanges({
    required String libraryPath,
    required String? revision,
    required String passphrase,
    required String databaseKey,
  }) async {
    final base = await _bases.find(libraryPath, revision);
    if (base == null) return true;
    return Isolate.run(
      () => _hasChanges(
        base,
        libraryPath,
        passphrase: passphrase,
        databaseKey: databaseKey,
      ),
    );
  }

  /// Merges the backup [remoteBytes] into the library at [libraryPath],
  /// which may stay open. [revision] names the common version.
  ///
  /// Writes nothing but documents while conflicts are open; see
  /// [MergeResult.applied].
  Future<MergeResult> merge({
    required String libraryPath,
    required String? revision,
    required Uint8List remoteBytes,
    required String passphrase,
    required String databaseKey,
    Map<String, MergeSide> choices = const {},
  }) async {
    final base = await _bases.find(libraryPath, revision);
    if (base == null) {
      throw const MergeUnavailableException('No common version is known.');
    }
    final workspace = await Directory.systemTemp.createTemp('classi-merge');
    try {
      final keys = await Isolate.run(
        () => _unpack(
          workspace: workspace,
          base: base,
          remoteBytes: remoteBytes,
          libraryPath: libraryPath,
          passphrase: passphrase,
          databaseKey: databaseKey,
        ),
      );
      final basePath = p.join(workspace.path, 'base', 'data.db');
      final remotePath = p.join(workspace.path, 'server', 'data.db');
      await _bringUpToDate(File(basePath), keys.base);
      await _bringUpToDate(File(remotePath), keys.remote);

      final result = await Isolate.run(
        () => MergeService().merge(
          basePath: basePath,
          localPath: DatabasePathService.databaseFilePathFor(libraryPath),
          remotePath: remotePath,
          baseKey: keys.base,
          localKey: databaseKey,
          remoteKey: keys.remote,
          choices: choices,
        ),
      );
      if (result.applied) {
        await _mergeSettings(libraryPath, basePath, remotePath, result);
      }
      return result;
    } finally {
      await workspace.delete(recursive: true);
    }
  }

  static Future<bool> _hasChanges(
    Directory base,
    String libraryPath, {
    required String passphrase,
    required String databaseKey,
  }) async {
    final basePath = p.join(base.path, 'data.db');
    final localPath = DatabasePathService.databaseFilePathFor(libraryPath);
    if (settingsDiffer(
      _readSettings('$basePath.settings.json'),
      _readSettings('$localPath.settings.json'),
    )) {
      return true;
    }
    return MergeService().hasChanges(
      basePath: basePath,
      localPath: localPath,
      baseKey: await _keyFor(
        File(basePath),
        passphrase: passphrase,
        like: File(localPath),
        likeKey: databaseKey,
      ),
      localKey: databaseKey,
    );
  }

  /// Unpacks both older versions, derives their keys and stores documents
  /// this device does not have. Runs off the UI isolate.
  static Future<({String base, String remote})> _unpack({
    required Directory workspace,
    required Directory base,
    required Uint8List remoteBytes,
    required String libraryPath,
    required String passphrase,
    required String databaseKey,
  }) async {
    final baseCopy = Directory(p.join(workspace.path, 'base'))..createSync();
    for (final file in base.listSync().whereType<File>()) {
      file.copySync(p.join(baseCopy.path, p.basename(file.path)));
    }
    final server = Directory(p.join(workspace.path, 'server'))..createSync();
    final archive = ZipDecoder().decodeBytes(remoteBytes);
    SyncBaseStore.extractLibrary(archive, server);

    final local = File(DatabasePathService.databaseFilePathFor(libraryPath));
    Future<String> keyFor(Directory directory) => _keyFor(
      File(p.join(directory.path, 'data.db')),
      passphrase: passphrase,
      like: local,
      likeKey: databaseKey,
    );
    final keys = (base: await keyFor(baseCopy), remote: await keyFor(server));

    // Content-addressed and only ever added, so it does no harm to have them
    // before the merge is through, whereas a row without its file would.
    final documents = Directory(
      DatabasePathService.documentsDirectoryFor(libraryPath),
    );
    for (final file in archive.files) {
      final name = p.posix.basename(file.name);
      if (!file.isFile ||
          file.name != 'documents/$name' ||
          !isDocumentFileName(name)) {
        continue;
      }
      final target = File(p.join(documents.path, name));
      if (target.existsSync()) continue;
      documents.createSync(recursive: true);
      target.writeAsBytesSync(file.content as List<int>, flush: true);
    }
    return keys;
  }

  /// Deriving a key is slow on purpose. Copies of one library mostly share
  /// their security file, and with it the key.
  static Future<String> _keyFor(
    File database, {
    required String passphrase,
    required File like,
    required String likeKey,
  }) async {
    final keyService = KeyService();
    final own = keyService.metadataFileFor(database);
    final other = keyService.metadataFileFor(like);
    if (own.existsSync() &&
        other.existsSync() &&
        own.readAsStringSync() == other.readAsStringSync()) {
      return likeKey;
    }
    try {
      return await keyService.deriveDatabaseKey(
        dbFile: database,
        passphrase: passphrase,
      );
    } on Object catch (error) {
      throw MergeUnavailableException('Cannot unlock $database: $error');
    }
  }

  /// Migrates an unpacked copy written by an older version of the app.
  Future<void> _bringUpToDate(File file, String key) async {
    final version = await readOnDiskSchemaVersion(
      dbFile: file,
      databaseKey: key,
    );
    if (version == null || version == 0) {
      throw const MergeUnavailableException('The backup cannot be read.');
    }
    if (version == AppDatabase.currentSchemaVersion) return;
    if (version > AppDatabase.currentSchemaVersion) {
      throw const MergeUnavailableException(
        'The backup was written by a newer version of the app.',
      );
    }
    final database = AppDatabase.open(dbFile: file, databaseKey: key);
    try {
      await database.customSelect('SELECT 1').getSingle();
      await database.checkpointAndTruncate();
    } finally {
      await database.close();
    }
  }

  Future<void> _mergeSettings(
    String libraryPath,
    String basePath,
    String remotePath,
    MergeResult result,
  ) async {
    final file = File(DatabasePathService.projectSettingsPathFor(libraryPath));
    final merged = mergeSettings(
      base: _readSettings('$basePath.settings.json'),
      local: _readSettings(file.path),
      remote: _readSettings('$remotePath.settings.json'),
      movedIds: result.movedIds,
    );
    await file.writeAsString(jsonEncode(merged), flush: true);
  }

  static Map<String, Object?> _readSettings(String path) {
    final file = File(path);
    if (!file.existsSync()) return {};
    try {
      final json = jsonDecode(file.readAsStringSync());
      return json is Map ? Map<String, Object?>.from(json) : {};
    } on FormatException {
      return {};
    }
  }
}
