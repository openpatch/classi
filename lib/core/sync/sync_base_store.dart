import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import '../storage/database_path_service.dart';

/// Keeps the last version of a library this device and the server had in
/// common, next to the library.
///
/// Comparing against it is what tells an entry changed here from one changed
/// elsewhere. It is as encrypted as the library itself, and never part of a
/// backup.
class SyncBaseStore {
  const SyncBaseStore();

  static const _revisionFile = 'revision';

  static Directory directoryFor(String libraryPath) => Directory(
    DatabasePathService.isPackagePath(libraryPath)
        ? p.join(libraryPath, 'sync-base')
        : '$libraryPath.sync-base',
  );

  /// Remembers the backup in [archiveBytes] as the common version.
  Future<void> save({
    required String libraryPath,
    required Uint8List archiveBytes,
    required String revision,
  }) async {
    final target = directoryFor(libraryPath);
    await Isolate.run(() {
      if (target.existsSync()) target.deleteSync(recursive: true);
      target.createSync(recursive: true);
      extractLibrary(ZipDecoder().decodeBytes(archiveBytes), target);
      // Last, so that a half-written base is never taken for a whole one.
      File(p.join(target.path, _revisionFile))
          .writeAsStringSync(revision, flush: true);
    });
  }

  /// The folder holding the version [revision], or `null` if a different one
  /// (or none) was remembered.
  Future<Directory?> find(String libraryPath, String? revision) async {
    if (revision == null) return null;
    final directory = directoryFor(libraryPath);
    final file = File(p.join(directory.path, _revisionFile));
    if (!await file.exists()) return null;
    return await file.readAsString() == revision ? directory : null;
  }

  /// Writes the database and its sidecars, but no documents, to [target].
  static void extractLibrary(Archive archive, Directory target) {
    for (final file in archive.files) {
      // Only plain names: an archive must not write anywhere else.
      if (!file.isFile || p.basename(file.name) != file.name) continue;
      if (!file.name.startsWith('data.db') || file.name.endsWith('-shm')) {
        continue;
      }
      File(p.join(target.path, file.name))
          .writeAsBytesSync(file.content as List<int>, flush: true);
    }
  }
}
