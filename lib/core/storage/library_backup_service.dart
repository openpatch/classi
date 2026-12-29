import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:webdav_client/webdav_client.dart' as webdav;

import '../sync/sync_base_store.dart';
import 'database_path_service.dart';

const String classiBackupExtension = '.classi-backup';
const String _backupManifestFileName = 'backup.json';
const int _backupFormatVersion = 1;
const String _canonicalDatabaseFileName = 'data.db';
const String _syncLockFileName = '.classi-sync.lock';
const Duration _syncLockLease = Duration(minutes: 2);
const int _syncLockVerifyJitterMs = 300;

/// Thrown by [LibraryBackupService.exportBackupToWebDav] when another device
/// currently holds the sync lock for the target folder.
///
/// This is expected, transient contention — not a corruption or connection
/// failure — so callers should surface it as "try again in a moment" rather
/// than a generic export error.
class WebDavSyncBusyException implements Exception {
  const WebDavSyncBusyException(this.message);

  final String message;

  @override
  String toString() => 'WebDavSyncBusyException: $message';
}

/// Thrown by [LibraryBackupService.exportBackupToWebDav] when the remote
/// backup has moved on to a revision this device never saw — i.e. another
/// device pushed a change since this device last synced.
///
/// The canonical backup is left untouched; this device's changes are
/// uploaded as a separate `_CONFLICT_` copy instead, so nothing is lost on
/// either side. The user needs to reconcile the two manually (the conflict
/// copy shows up alongside the canonical one in the backup list).
class WebDavSyncConflictException implements Exception {
  const WebDavSyncConflictException({
    required this.message,
    this.conflictingDeviceName,
    this.conflictRemotePath,
    this.canonicalRevision,
  });

  final String message;

  /// The device that produced the remote revision this export conflicts
  /// with, if known.
  final String? conflictingDeviceName;

  /// Where this device's own changes were parked, so callers can point the
  /// user straight at the conflict instead of making them hunt for it in
  /// the backup list.
  final String? conflictRemotePath;

  /// The canonical revision this export lost to. Resolving the conflict in
  /// favour of this device means adopting this token first.
  final String? canonicalRevision;

  @override
  String toString() => 'WebDavSyncConflictException: $message';
}

class WebDavBackupEntry {
  const WebDavBackupEntry({
    required this.fileName,
    required this.libraryName,
    required this.remotePath,
    this.modifiedAt,
    this.sizeBytes,
    this.deviceId,
    this.deviceName,
    this.revision,
  });

  final String fileName;
  final String libraryName;
  final String remotePath;
  final DateTime? modifiedAt;
  final int? sizeBytes;

  /// The device that uploaded this backup, if known. `null` for backups
  /// exported before device attribution was introduced, or when the sidecar
  /// metadata file could not be read.
  final String? deviceId;
  final String? deviceName;

  /// This backup's own revision token from its sidecar, if known. Used to
  /// reconcile a sync conflict (see [WebDavSyncConflictException]) by
  /// telling the exporter which remote revision it is now superseding.
  final String? revision;

  /// Whether this is a `_CONFLICT_` copy uploaded when a device's export
  /// found the canonical backup had moved on to a revision it never saw.
  bool get isConflict =>
      LibraryBackupService.isConflictBackupFileName(fileName);
}

/// Metadata read from a backup's `.meta.json` sidecar: which device
/// produced it and its place in the revision chain (see
/// [LibraryBackupService.exportBackupToWebDav]'s conflict detection).
class WebDavBackupDeviceInfo {
  const WebDavBackupDeviceInfo({this.deviceId, this.deviceName, this.revision});

  final String? deviceId;
  final String? deviceName;

  /// This backup's own revision token, or `null` for backups exported
  /// before revision tracking existed.
  final String? revision;
}

const String _documentsEntryPrefix = 'documents/';

/// Whether [name] is a stored document: `<sha256>.<ext>`, nothing else.
bool isDocumentFileName(String name) =>
    RegExp(r'^[0-9a-f]{64}\.[a-z0-9]{1,8}$').hasMatch(name);

class LibraryBackupService {
  static const _syncBases = SyncBaseStore();

  /// Remembers an uploaded or restored backup as the version this device and
  /// the server have in common. Without it the next divergence cannot be
  /// merged and ends in the choice between two whole versions, so a failure
  /// is no reason to fail the backup itself.
  Future<void> rememberSyncBase({
    required String databasePath,
    required Uint8List archiveBytes,
    required String? revision,
  }) async {
    if (revision == null) return;
    try {
      await _syncBases.save(
        libraryPath: databasePath,
        archiveBytes: archiveBytes,
        revision: revision,
      );
    } on Object catch (error, stackTrace) {
      developer.log(
        'Could not remember the synced version',
        name: 'classi.backup',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// The revision a downloaded backup carries in its manifest.
  static String? revisionOf(Uint8List archiveBytes) {
    final manifest = ZipDecoder()
        .decodeBytes(archiveBytes)
        .findFile(_backupManifestFileName);
    if (manifest == null) return null;
    final json = jsonDecode(utf8.decode(manifest.content as List<int>));
    return (json as Map<String, dynamic>)['revision'] as String?;
  }

  /// Builds a `.classi-backup` ZIP archive from the current database files
  /// and returns the raw bytes.
  ///
  /// [exportedAt] sets the `exportedAt` timestamp in the manifest. Defaults
  /// to the current UTC time when not provided.
  Future<Uint8List> buildBackupArchive(
    String sourceDatabasePath, {
    DateTime? exportedAt,
    String? deviceId,
    String? deviceName,
    String? revision,
    String? parentRevision,
  }) async {
    final normalizedSourcePath = p.normalize(sourceDatabasePath);
    developer.log(
      'buildBackupArchive: path=$normalizedSourcePath',
      name: 'classi.backup',
    );
    final archive = Archive();
    archive.addFile(
      ArchiveFile.string(
        _backupManifestFileName,
        jsonEncode({
          'formatVersion': _backupFormatVersion,
          'libraryName': _libraryNameForPath(normalizedSourcePath),
          'exportedAt': (exportedAt ?? DateTime.now().toUtc())
              .toIso8601String(),
          'deviceId': ?deviceId,
          'deviceName': ?deviceName,
          'revision': ?revision,
          'parentRevision': ?parentRevision,
        }),
      ),
    );

    for (final entry in _artifactEntryNamesFor(normalizedSourcePath).entries) {
      final sourceFile = File(entry.key);
      if (!await sourceFile.exists()) {
        developer.log(
          'buildBackupArchive: skipping missing file ${entry.key}',
          name: 'classi.backup',
        );
        continue;
      }
      final bytes = await sourceFile.readAsBytes();
      developer.log(
        'buildBackupArchive: adding ${entry.value} (${bytes.length} bytes)',
        name: 'classi.backup',
      );
      archive.addFile(ArchiveFile(entry.value, bytes.length, bytes));
    }

    // Exam PDFs live next to the database, not in it.
    final documents = Directory(
      DatabasePathService.documentsDirectoryFor(normalizedSourcePath),
    );
    if (await documents.exists()) {
      await for (final entity in documents.list()) {
        if (entity is! File) continue;
        final name = p.basename(entity.path);
        if (!isDocumentFileName(name)) continue;
        final bytes = await entity.readAsBytes();
        archive.addFile(
          ArchiveFile('$_documentsEntryPrefix$name', bytes.length, bytes),
        );
      }
    }

    final encoded = Uint8List.fromList(ZipEncoder().encode(archive));
    developer.log(
      'buildBackupArchive: archive size=${encoded.length} bytes',
      name: 'classi.backup',
    );
    return encoded;
  }

  /// Restores a backup archive from [bytes] into [destinationDatabasePath].
  ///
  /// Returns the restored backup's `revision` token from its manifest, or
  /// `null` for a backup exported before revision tracking existed. Callers
  /// should record this as the new "last known revision" for the library so
  /// the next export can detect whether the remote moved on in the
  /// meantime.
  Future<String?> restoreBackupFromBytes({
    required Uint8List bytes,
    required String destinationDatabasePath,
  }) async {
    final archive = ZipDecoder().decodeBytes(bytes);
    final manifestFile = archive.findFile(_backupManifestFileName);
    if (manifestFile == null) throw StateError('Backup manifest missing.');

    final manifestBytes = manifestFile.content as List<int>;
    final manifestJson =
        jsonDecode(utf8.decode(manifestBytes)) as Map<String, dynamic>;
    if (manifestJson['formatVersion'] != _backupFormatVersion) {
      throw StateError('Unsupported backup format.');
    }

    if (DatabasePathService.isPackagePath(destinationDatabasePath)) {
      final destinationDirectory = Directory(destinationDatabasePath);
      if (await destinationDirectory.exists()) {
        await destinationDirectory.delete(recursive: true);
      }
      await destinationDirectory.create(recursive: true);
    } else {
      for (final artifactPath in DatabasePathService.artifactPathsFor(
        destinationDatabasePath,
      )) {
        final file = File(artifactPath);
        if (await file.exists()) await file.delete();
      }
      final documents = Directory(
        DatabasePathService.documentsDirectoryFor(destinationDatabasePath),
      );
      if (await documents.exists()) await documents.delete(recursive: true);
    }

    final destinationByEntryName = {
      for (final entry in _artifactEntryNamesFor(
        destinationDatabasePath,
      ).entries)
        entry.value: entry.key,
    };

    var restoredDatabase = false;
    var restoredSecurityMetadata = false;

    for (final file in archive.files) {
      if (!file.isFile || file.name == _backupManifestFileName) continue;

      if (file.name.startsWith(_documentsEntryPrefix)) {
        final name = file.name.substring(_documentsEntryPrefix.length);
        // Only plain content-addressed names: an archive must not be able to
        // write outside the documents folder.
        if (!isDocumentFileName(name)) continue;
        final target = File(
          p.join(
            DatabasePathService.documentsDirectoryFor(destinationDatabasePath),
            name,
          ),
        );
        await target.parent.create(recursive: true);
        await target.writeAsBytes(file.content as List<int>, flush: true);
        continue;
      }

      final destinationPath = destinationByEntryName[file.name];
      if (destinationPath == null) continue;

      final fileBytes = file.content as List<int>;
      final destinationFile = File(destinationPath);
      await destinationFile.parent.create(recursive: true);
      await destinationFile.writeAsBytes(fileBytes, flush: true);

      if (file.name == _canonicalDatabaseFileName) restoredDatabase = true;
      if (file.name.endsWith('.security.json')) restoredSecurityMetadata = true;
    }

    if (!restoredDatabase || !restoredSecurityMetadata) {
      throw StateError('Backup archive is incomplete.');
    }

    final revision = manifestJson['revision'] as String?;
    await rememberSyncBase(
      databasePath: destinationDatabasePath,
      archiveBytes: bytes,
      revision: revision,
    );
    return revision;
  }

  /// Builds a backup archive in memory and uploads it atomically to the
  /// WebDAV server.
  ///
  /// The upload goes to a `.tmp` file first, then the existing backup (if any)
  /// is archived as a timestamped copy, and the `.tmp` file is renamed to the
  /// canonical backup name. Older archived versions beyond [maxVersions] are
  /// pruned. The whole sequence runs under a best-effort sync lock (see
  /// [_trySyncLockAcquire]) so two devices exporting at the same moment don't
  /// interleave their archive/rename/prune steps.
  ///
  /// [parentRevision] should be the revision this device last saw for this
  /// library (its own last export, or whatever it last restored) — pass
  /// `null` if this device has never synced this library before. If the
  /// remote's current revision doesn't match, another device pushed a
  /// change this device never saw: rather than silently overwriting it,
  /// this uploads the local changes as a separate `_CONFLICT_` copy and
  /// throws [WebDavSyncConflictException], leaving the canonical backup
  /// untouched.
  ///
  /// Throws [WebDavSyncBusyException] if another device currently holds the
  /// sync lock.
  ///
  /// Returns the UTC [DateTime] embedded as `exportedAt` in the manifest.
  Future<DateTime> exportBackupToWebDav({
    required webdav.Client client,
    required String sourceDatabasePath,
    required String serverPath,
    int maxVersions = 3,
    String? deviceId,
    String? deviceName,
    String? parentRevision,
  }) async {
    await client.mkdirAll(serverPath);

    final lockOwnerId = deviceId ?? _fallbackSyncLockOwnerId();
    final lockAcquired = await _trySyncLockAcquire(
      client: client,
      serverPath: serverPath,
      ownerId: lockOwnerId,
    );
    if (!lockAcquired) {
      throw const WebDavSyncBusyException(
        'Another device is syncing this library right now.',
      );
    }

    try {
      final canonicalName = backupFileNameForDatabasePath(sourceDatabasePath);
      final canonicalPath = _joinServerPath(serverPath, canonicalName);

      // Detect whether the remote moved on to a revision we never saw.
      // A remote with no revision at all (nothing uploaded yet, or an old
      // backup that predates revision tracking) is not a conflict — there's
      // nothing to compare against, so fail open rather than block export
      // forever on a pre-existing legacy backup.
      final existingRemote = await _readMetaSidecar(
        client: client,
        backupPath: canonicalPath,
      );
      final remoteRevision = existingRemote.revision;
      if (remoteRevision != null && remoteRevision != parentRevision) {
        final exportedAt = DateTime.now().toUtc();
        final revision = _randomToken();
        final bytes = await buildBackupArchive(
          sourceDatabasePath,
          exportedAt: exportedAt,
          deviceId: deviceId,
          deviceName: deviceName,
          revision: revision,
          parentRevision: parentRevision,
        );
        final stem = p.basenameWithoutExtension(canonicalName);
        // Key the conflict copy on the device rather than the moment it was
        // made. A conflict does not clear itself — every sync until the user
        // resolves it lands here again — so a timestamped name would leave a
        // new file behind on each attempt. One file per device instead, which
        // later syncs overwrite with the current local state.
        final conflictToken = deviceId ?? _timestampStamp(exportedAt);
        final conflictName =
            '${stem}_CONFLICT_$conflictToken$classiBackupExtension';
        final conflictPath = _joinServerPath(serverPath, conflictName);
        developer.log(
          'exportBackupToWebDav: conflict detected, uploading as $conflictName',
          name: 'classi.backup',
        );
        await client.write(conflictPath, bytes);
        await _writeMetaSidecar(
          client: client,
          backupPath: conflictPath,
          deviceId: deviceId,
          deviceName: deviceName,
          exportedAt: exportedAt,
          revision: revision,
          parentRevision: parentRevision,
        );
        throw WebDavSyncConflictException(
          message:
              'Another device changed this library since this device last '
              'synced. Saved local changes as a separate copy instead of '
              'overwriting the newer backup.',
          conflictingDeviceName: existingRemote.deviceName,
          conflictRemotePath: conflictPath,
          canonicalRevision: remoteRevision,
        );
      }

      final exportedAt = DateTime.now().toUtc();
      final revision = _randomToken();
      final bytes = await buildBackupArchive(
        sourceDatabasePath,
        exportedAt: exportedAt,
        deviceId: deviceId,
        deviceName: deviceName,
        revision: revision,
        parentRevision: parentRevision,
      );
      final tmpPath = '$canonicalPath.tmp';
      developer.log(
        'exportBackupToWebDav: uploading to $tmpPath (${bytes.length} bytes)',
        name: 'classi.backup',
      );
      await client.write(tmpPath, bytes);
      await _writeMetaSidecar(
        client: client,
        backupPath: tmpPath,
        deviceId: deviceId,
        deviceName: deviceName,
        exportedAt: exportedAt,
        revision: revision,
        parentRevision: parentRevision,
      );

      // Archive the current canonical backup before replacing it.
      await _archiveExistingBackup(
        client: client,
        serverPath: serverPath,
        canonicalName: canonicalName,
        canonicalPath: canonicalPath,
      );

      // Atomically promote the tmp file to the canonical name.
      developer.log(
        'exportBackupToWebDav: renaming $tmpPath → $canonicalPath',
        name: 'classi.backup',
      );
      await client.rename(tmpPath, canonicalPath, true);
      await _renameMetaSidecar(
        client: client,
        fromBackupPath: tmpPath,
        toBackupPath: canonicalPath,
      );

      await rememberSyncBase(
        databasePath: sourceDatabasePath,
        archiveBytes: bytes,
        revision: revision,
      );

      // Prune old archived versions.
      await _pruneArchivedVersions(
        client: client,
        serverPath: serverPath,
        canonicalName: canonicalName,
        maxVersions: maxVersions,
      );

      // This device had acknowledged the remote revision, so a conflict copy
      // it parked earlier is settled: leaving it would keep reporting a
      // conflict between two versions from this same device. Not done when
      // the remote revision was unknown — then nothing was acknowledged.
      if (deviceId != null && remoteRevision != null) {
        await _archiveOwnConflictCopy(
          client: client,
          serverPath: serverPath,
          canonicalName: canonicalName,
          deviceId: deviceId,
        );
      }

      developer.log('exportBackupToWebDav: done', name: 'classi.backup');
      return exportedAt;
    } finally {
      await _syncLockRelease(
        client: client,
        serverPath: serverPath,
        ownerId: lockOwnerId,
      );
    }
  }

  /// Archives the conflict copy [deviceId] parked earlier, if there is one.
  /// Copies parked by other devices are left alone: they are still open.
  Future<void> _archiveOwnConflictCopy({
    required webdav.Client client,
    required String serverPath,
    required String canonicalName,
    required String deviceId,
  }) async {
    final stem = p.basenameWithoutExtension(canonicalName);
    final conflictName = '${stem}_CONFLICT_$deviceId$classiBackupExtension';
    final names = await listConflictCopyNames(
      client: client,
      serverPath: serverPath,
      libraryName: libraryNameForBackupFile(canonicalName),
    );
    if (names == null || !names.contains(conflictName)) return;
    await archiveResolvedConflictCopy(
      client: client,
      serverPath: serverPath,
      conflictFileName: conflictName,
    );
  }

  Future<void> _archiveExistingBackup({
    required webdav.Client client,
    required String serverPath,
    required String canonicalName,
    required String canonicalPath,
  }) async {
    try {
      final props = await client.readProps(canonicalPath);
      final mTime = props.mTime;
      if (mTime == null) return;
      final stamp = _timestampStamp(mTime);
      final stem = p.basenameWithoutExtension(canonicalName);
      final archivedName = '${stem}_$stamp$classiBackupExtension';
      final archivedPath = _joinServerPath(serverPath, archivedName);
      developer.log(
        'exportBackupToWebDav: archiving existing backup as $archivedName',
        name: 'classi.backup',
      );
      await client.rename(canonicalPath, archivedPath, true);
      await _renameMetaSidecar(
        client: client,
        fromBackupPath: canonicalPath,
        toBackupPath: archivedPath,
      );
    } catch (_) {
      // No existing file or server does not support rename — proceed.
    }
  }

  Future<void> _pruneArchivedVersions({
    required webdav.Client client,
    required String serverPath,
    required String canonicalName,
    required int maxVersions,
  }) async {
    if (maxVersions <= 1) return;
    try {
      final stem = p.basenameWithoutExtension(canonicalName);
      final files = await client.readDir(serverPath);
      final archived = files.where((f) {
        final name = f.name ?? p.basename(f.path ?? '');
        // Match on the archived-timestamp suffix, not on a `<stem>_`
        // prefix: a second library called `MyClass_2026` shares that
        // prefix and its canonical backup is not our history to delete.
        // `_CONFLICT_` copies are excluded too — they are not superseded
        // history, they hold changes no other backup has.
        return isBackupFilePath(name) &&
            isArchivedBackupFileName(name) &&
            libraryNameForBackupFile(name) == stem;
      }).toList();

      // Sort oldest first (by mTime ascending).
      archived.sort((a, b) {
        final at = a.mTime;
        final bt = b.mTime;
        if (at == null && bt == null) return 0;
        if (at == null) return -1;
        if (bt == null) return 1;
        return at.compareTo(bt);
      });

      // Keep the newest (maxVersions - 1) archived copies (the canonical
      // counts as one version).
      final keepCount = maxVersions - 1;
      if (archived.length > keepCount) {
        final toDelete = archived.sublist(0, archived.length - keepCount);
        for (final file in toDelete) {
          final name = file.name ?? p.basename(file.path ?? '');
          developer.log(
            'exportBackupToWebDav: pruning $name',
            name: 'classi.backup',
          );
          try {
            await client.remove(_joinServerPath(serverPath, name));
          } catch (_) {}
          try {
            await client.remove(
              _metaSidecarPath(_joinServerPath(serverPath, name)),
            );
          } catch (_) {}
        }
      }
    } catch (_) {
      // Pruning is best-effort.
    }
  }

  /// Downloads the backup at [remotePath] and returns its raw bytes.
  Future<Uint8List> downloadBackupFromWebDav({
    required webdav.Client client,
    required String remotePath,
  }) async {
    final bytes = await client.read(remotePath);
    return Uint8List.fromList(bytes);
  }

  /// Returns the last-modified time of the backup file on the WebDAV server,
  /// or `null` if the file does not exist or cannot be reached.
  Future<DateTime?> getRemoteBackupModifiedAt({
    required webdav.Client client,
    required String serverPath,
    required String backupFileName,
  }) async {
    try {
      final remotePath = _joinServerPath(serverPath, backupFileName);
      final props = await client.readProps(remotePath);
      return props.mTime;
    } catch (_) {
      return null;
    }
  }

  /// Reads the device attribution sidecar for the backup at [remotePath],
  /// or an empty [WebDavBackupDeviceInfo] if none exists or it cannot be
  /// read (e.g. an older backup exported before device attribution existed).
  Future<WebDavBackupDeviceInfo> getRemoteBackupDeviceInfo({
    required webdav.Client client,
    required String remotePath,
  }) => _readMetaSidecar(client: client, backupPath: remotePath);

  /// Lists backup archives available on the WebDAV server path.
  ///
  /// Both canonical (`name.classi-backup`) and archived
  /// (`name_TIMESTAMP.classi-backup`) files are returned and sorted newest
  /// first.
  Future<List<WebDavBackupEntry>> listRemoteBackups({
    required webdav.Client client,
    required String serverPath,
  }) async {
    final files = await client.readDir(serverPath);
    final candidates =
        <({String fileName, DateTime? modifiedAt, int? sizeBytes})>[];

    for (final file in files) {
      if (file.isDir == true) {
        continue;
      }

      final fileName = file.name ?? p.basename(file.path ?? '');
      if (fileName.isEmpty || !isBackupFilePath(fileName)) {
        continue;
      }

      candidates.add((
        fileName: fileName,
        modifiedAt: file.mTime,
        sizeBytes: file.size,
      ));
    }

    final remotePaths = [
      for (final candidate in candidates)
        _joinServerPath(serverPath, candidate.fileName),
    ];
    final deviceInfos = await Future.wait([
      for (final remotePath in remotePaths)
        _readMetaSidecar(client: client, backupPath: remotePath),
    ]);

    final backups = <WebDavBackupEntry>[
      for (var index = 0; index < candidates.length; index++)
        WebDavBackupEntry(
          fileName: candidates[index].fileName,
          libraryName: libraryNameForBackupFile(candidates[index].fileName),
          remotePath: remotePaths[index],
          modifiedAt: candidates[index].modifiedAt,
          sizeBytes: candidates[index].sizeBytes,
          deviceId: deviceInfos[index].deviceId,
          deviceName: deviceInfos[index].deviceName,
          revision: deviceInfos[index].revision,
        ),
    ];

    backups.sort((left, right) {
      final leftModified = left.modifiedAt;
      final rightModified = right.modifiedAt;
      if (leftModified != null && rightModified != null) {
        final byModified = rightModified.compareTo(leftModified);
        if (byModified != 0) {
          return byModified;
        }
      } else if (rightModified != null) {
        return 1;
      } else if (leftModified != null) {
        return -1;
      }

      return left.libraryName.toLowerCase().compareTo(
        right.libraryName.toLowerCase(),
      );
    });

    return backups;
  }

  /// Names of the unresolved `_CONFLICT_` copies for [libraryName] in
  /// [serverPath], newest-name-last, or `null` if the listing could not be
  /// performed.
  ///
  /// The `null` matters: an unreachable server must not read as "no
  /// conflicts", or going offline would clear a conflict the user still has
  /// to resolve.
  ///
  /// Deliberately lighter than [listRemoteBackups]: it reads the directory
  /// and nothing else, so the sync-status check can ask "is there a conflict
  /// here?" on every pass without a sidecar fetch per backup.
  Future<List<String>?> listConflictCopyNames({
    required webdav.Client client,
    required String serverPath,
    required String libraryName,
  }) async {
    try {
      final files = await client.readDir(serverPath);
      final conflicts = <String>[
        for (final file in files)
          if (file.isDir != true)
            if (_conflictCopyNameFor(file, libraryName) case final String name)
              name,
      ]..sort();
      return conflicts;
    } catch (_) {
      return null;
    }
  }

  static String? _conflictCopyNameFor(webdav.File file, String libraryName) {
    final name = file.name ?? p.basename(file.path ?? '');
    if (name.isEmpty ||
        !isBackupFilePath(name) ||
        !isConflictBackupFileName(name) ||
        libraryNameForBackupFile(name) != libraryName) {
      return null;
    }
    return name;
  }

  /// Moves a resolved `_CONFLICT_` copy out of the conflict namespace by
  /// renaming it to an ordinary archived version.
  ///
  /// Resolving a conflict must not delete either side — the copy holds
  /// changes the user may still want — but leaving it named `_CONFLICT_`
  /// would keep every device reporting the conflict forever. Archiving it
  /// keeps it restorable from the backup list while clearing the flag.
  ///
  /// Best-effort: a failure here leaves the conflict flagged, which is the
  /// safe direction.
  Future<void> archiveResolvedConflictCopy({
    required webdav.Client client,
    required String serverPath,
    required String conflictFileName,
    DateTime? resolvedAt,
  }) async {
    try {
      final libraryName = libraryNameForBackupFile(conflictFileName);
      final stamp = _timestampStamp(resolvedAt ?? DateTime.now().toUtc());
      final archivedName = '${libraryName}_$stamp$classiBackupExtension';
      final conflictPath = _joinServerPath(serverPath, conflictFileName);
      final archivedPath = _joinServerPath(serverPath, archivedName);
      developer.log(
        'archiveResolvedConflictCopy: $conflictFileName → $archivedName',
        name: 'classi.backup',
      );
      await client.rename(conflictPath, archivedPath, true);
      await _renameMetaSidecar(
        client: client,
        fromBackupPath: conflictPath,
        toBackupPath: archivedPath,
      );
    } catch (_) {
      // Leaving the conflict in place is the safe failure.
    }
  }

  /// Pairs each unresolved `_CONFLICT_` copy in [backups] with the canonical
  /// backup of the same library.
  ///
  /// Only the newest conflict per library is returned — older ones are
  /// superseded snapshots of the same device's local state. [backups] is
  /// expected newest-first, as [listRemoteBackups] returns it.
  ///
  /// Pass [libraryName] to narrow the result to a single library.
  static List<({WebDavBackupEntry canonical, WebDavBackupEntry conflict})>
  pendingConflictPairs(List<WebDavBackupEntry> backups, {String? libraryName}) {
    final seenLibraries = <String>{};
    final pairs =
        <({WebDavBackupEntry canonical, WebDavBackupEntry conflict})>[];
    for (final entry in backups) {
      if (!entry.isConflict) continue;
      if (libraryName != null && entry.libraryName != libraryName) continue;
      if (!seenLibraries.add(entry.libraryName)) continue;

      final canonicalFileName = '${entry.libraryName}$classiBackupExtension';
      for (final candidate in backups) {
        if (!candidate.isConflict && candidate.fileName == canonicalFileName) {
          pairs.add((canonical: candidate, conflict: entry));
          break;
        }
      }
    }
    return pairs;
  }

  /// Builds the full remote path for a backup from [serverPath] and [databasePath].
  static String remoteBackupPath(String serverPath, String databasePath) =>
      _joinServerPath(serverPath, backupFileNameForDatabasePath(databasePath));

  static String backupFileNameForDatabasePath(String databasePath) =>
      '${_libraryNameForPath(databasePath)}$classiBackupExtension';

  /// Matches the `_CONFLICT_<token>` suffix appended to the canonical
  /// library name for conflict copies.
  ///
  /// The token is the uploading device's id
  /// (`MyClass_CONFLICT_a1b2c3d4e5f60718`) so a device parks its unresolved
  /// changes in one stable file instead of a new one per sync. Backups
  /// written before that also match, where the token was a timestamp
  /// (`MyClass_CONFLICT_20260507T080000Z`).
  static final RegExp _conflictSuffixPattern = RegExp(
    r'_CONFLICT_[A-Za-z0-9-]+$',
  );

  /// Whether [fileName] names a `_CONFLICT_` copy rather than a canonical or
  /// archived backup.
  static bool isConflictBackupFileName(String fileName) =>
      _conflictSuffixPattern.hasMatch(p.basenameWithoutExtension(fileName));

  /// Matches the `_<timestamp>` suffix appended to the canonical library name
  /// for archived copies, e.g. `MyClass_20260506T143200Z`.
  ///
  /// The trailing `Z` is optional: it was missing from names written by
  /// earlier versions, and those files are still on people's servers.
  static final RegExp _archivedTimestampPattern = RegExp(r'_\d{8}T\d{6}Z?$');

  /// Whether [fileName] names an archived (superseded) copy of a backup
  /// rather than a canonical or `_CONFLICT_` one.
  static bool isArchivedBackupFileName(String fileName) =>
      !isConflictBackupFileName(fileName) &&
      _archivedTimestampPattern.hasMatch(p.basenameWithoutExtension(fileName));

  static String libraryNameForBackupFile(String backupFilePath) {
    final stem = _libraryNameForPath(backupFilePath);
    final withoutConflictSuffix = stem.replaceFirst(_conflictSuffixPattern, '');
    if (withoutConflictSuffix != stem) {
      return withoutConflictSuffix;
    }
    return stem.replaceFirst(_archivedTimestampPattern, '');
  }

  static bool isBackupFilePath(String path) =>
      p.basename(path).toLowerCase().endsWith(classiBackupExtension);

  /// Joins a WebDAV directory path and a file name into a full remote path.
  static String joinServerPath(String dir, String fileName) {
    final normalized = dir.endsWith('/') ? dir : '$dir/';
    return '$normalized$fileName';
  }

  static String _joinServerPath(String dir, String fileName) =>
      joinServerPath(dir, fileName);

  static String _libraryNameForPath(String path) =>
      p.basenameWithoutExtension(p.normalize(path));

  static String _metaSidecarPath(String backupPath) => '$backupPath.meta.json';

  /// Formats [dt] as the compact UTC timestamp used in archived/conflict
  /// backup file names, e.g. `20260507T080000Z`.
  static String _timestampStamp(DateTime dt) {
    final iso = dt.toUtc().toIso8601String();
    return '${iso.replaceAll(':', '').replaceAll('-', '').split('.').first}Z';
  }

  /// Uploads the attribution/revision sidecar for [backupPath]. Best-effort:
  /// this metadata is for display and conflict detection, so a failure here
  /// must never break the backup export itself.
  Future<void> _writeMetaSidecar({
    required webdav.Client client,
    required String backupPath,
    required String? deviceId,
    required String? deviceName,
    required DateTime exportedAt,
    String? revision,
    String? parentRevision,
  }) async {
    try {
      final metaBytes = utf8.encode(
        jsonEncode({
          'deviceId': ?deviceId,
          'deviceName': ?deviceName,
          'exportedAt': exportedAt.toIso8601String(),
          'revision': ?revision,
          'parentRevision': ?parentRevision,
        }),
      );
      await client.write(_metaSidecarPath(backupPath), metaBytes);
    } catch (_) {
      // Best-effort; the backup itself already succeeded.
    }
  }

  /// Renames the device-attribution sidecar alongside a backup rename.
  /// Best-effort: an older backup may not have a sidecar to rename.
  Future<void> _renameMetaSidecar({
    required webdav.Client client,
    required String fromBackupPath,
    required String toBackupPath,
  }) async {
    try {
      await client.rename(
        _metaSidecarPath(fromBackupPath),
        _metaSidecarPath(toBackupPath),
        true,
      );
    } catch (_) {
      // No sidecar to rename — proceed.
    }
  }

  Future<WebDavBackupDeviceInfo> _readMetaSidecar({
    required webdav.Client client,
    required String backupPath,
  }) async {
    try {
      final metaBytes = await client.read(_metaSidecarPath(backupPath));
      final metaJson =
          jsonDecode(utf8.decode(metaBytes)) as Map<String, dynamic>;
      return WebDavBackupDeviceInfo(
        deviceId: metaJson['deviceId'] as String?,
        deviceName: metaJson['deviceName'] as String?,
        revision: metaJson['revision'] as String?,
      );
    } catch (_) {
      return const WebDavBackupDeviceInfo();
    }
  }

  // --- Sync lock -------------------------------------------------------
  //
  // WebDAV servers vary in their support for the native LOCK/UNLOCK methods
  // (RFC 4918), so rather than depend on that this uses a plain lock file
  // any WebDAV server can store: `<serverPath>/.classi-sync.lock`, holding
  // `{deviceId, acquiredAt}` as JSON.
  //
  // Acquisition is "write, then read back and check we're still the
  // recorded owner" rather than a true atomic compare-and-swap — this is a
  // best-effort, advisory lock, not a hard guarantee. It's good enough to
  // catch the common case (two devices syncing within moments of each
  // other) without depending on WebDAV features not every server offers.
  // A lease (see [_syncLockLease]) makes a lock left behind by a crashed or
  // killed app expire automatically rather than wedging the folder forever.

  static String _syncLockPath(String serverPath) =>
      _joinServerPath(serverPath, _syncLockFileName);

  /// Whether a lock acquired at [acquiredAt] has outlived its lease and
  /// should be treated as abandoned. Exposed for testing the time math
  /// without needing a WebDAV round-trip.
  static bool isSyncLockExpired(DateTime acquiredAt, {DateTime? now}) =>
      (now ?? DateTime.now().toUtc()).difference(acquiredAt) > _syncLockLease;

  Future<bool> _trySyncLockAcquire({
    required webdav.Client client,
    required String serverPath,
    required String ownerId,
  }) async {
    final lockPath = _syncLockPath(serverPath);

    final existing = await _readSyncLock(client: client, lockPath: lockPath);
    if (existing != null &&
        existing.deviceId != ownerId &&
        !isSyncLockExpired(existing.acquiredAt)) {
      return false;
    }

    await client.write(
      lockPath,
      utf8.encode(
        jsonEncode({
          'deviceId': ownerId,
          'acquiredAt': DateTime.now().toUtc().toIso8601String(),
        }),
      ),
    );

    // Give a concurrent writer a moment to finish its own write, then check
    // whether we're actually the one left recorded as the owner.
    await Future<void>.delayed(
      Duration(milliseconds: Random().nextInt(_syncLockVerifyJitterMs)),
    );
    final afterWrite = await _readSyncLock(client: client, lockPath: lockPath);
    return afterWrite?.deviceId == ownerId;
  }

  /// Releases the sync lock, but only if [ownerId] still holds it — never
  /// removes a lock another device has since (legitimately) acquired.
  Future<void> _syncLockRelease({
    required webdav.Client client,
    required String serverPath,
    required String ownerId,
  }) async {
    final lockPath = _syncLockPath(serverPath);
    final existing = await _readSyncLock(client: client, lockPath: lockPath);
    if (existing == null || existing.deviceId != ownerId) return;

    try {
      await client.remove(lockPath);
    } catch (_) {
      // Best-effort; the lease will expire it regardless.
    }
  }

  Future<({String deviceId, DateTime acquiredAt})?> _readSyncLock({
    required webdav.Client client,
    required String lockPath,
  }) async {
    try {
      final bytes = await client.read(lockPath);
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final deviceId = json['deviceId'] as String?;
      final acquiredAt = DateTime.tryParse(json['acquiredAt'] as String? ?? '');
      if (deviceId == null || acquiredAt == null) return null;
      return (deviceId: deviceId, acquiredAt: acquiredAt);
    } catch (_) {
      return null;
    }
  }

  String _fallbackSyncLockOwnerId() => _randomToken();

  /// A short random opaque hex token, used for the sync lock's fallback
  /// owner id and for revision tokens.
  String _randomToken() {
    final random = Random.secure();
    return List<int>.generate(
      8,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  Map<String, String> _artifactEntryNamesFor(String databasePath) {
    final databaseFilePath = DatabasePathService.databaseFilePathFor(
      databasePath,
    );
    return {
      for (final artifactPath in DatabasePathService.artifactPathsFor(
        databasePath,
      ))
        artifactPath:
            '$_canonicalDatabaseFileName${artifactPath.substring(databaseFilePath.length)}',
    };
  }
}
