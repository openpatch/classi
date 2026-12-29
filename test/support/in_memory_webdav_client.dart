import 'dart:typed_data';

import 'package:classi/core/storage/library_backup_service.dart';
import 'package:path/path.dart' as p;
import 'package:webdav_client/webdav_client.dart' as webdav;

/// An in-memory stand-in for a WebDAV server, so the export path — conflict
/// detection, conflict-copy naming, archiving and pruning — can be exercised
/// end to end without a network.
class InMemoryWebDavClient extends webdav.Client {
  InMemoryWebDavClient()
    : super(
        uri: 'memory://',
        c: webdav.WdDio(),
        auth: webdav.Auth(user: '', pwd: ''),
      );

  // dio's CancelToken is not a direct dependency of this package; the
  // overrides widen it to dynamic, which is a legal supertype here.
  final Map<String, Uint8List> files = {};
  final Map<String, DateTime> modified = {};

  /// Advanced by hand so archived copies get distinct timestamps without the
  /// test having to sleep.
  DateTime clock = DateTime.utc(2026, 5, 1, 12);

  List<String> get backupNames => [
    for (final path in files.keys)
      if (LibraryBackupService.isBackupFilePath(path)) p.basename(path),
  ]..sort();

  @override
  Future<void> mkdirAll(String path, [dynamic cancelToken]) async {}

  @override
  Future<List<webdav.File>> readDir(String path, [dynamic cancelToken]) async {
    final dir = path.endsWith('/') ? path : '$path/';
    return [
      for (final entry in files.entries)
        if (p.dirname(entry.key) == p.dirname('${dir}x'))
          webdav.File(
            path: entry.key,
            name: p.basename(entry.key),
            isDir: false,
            size: entry.value.length,
            mTime: modified[entry.key],
          ),
    ];
  }

  @override
  Future<webdav.File> readProps(String path, [dynamic cancelToken]) async {
    final bytes = files[path];
    if (bytes == null) throw StateError('404 $path');
    return webdav.File(
      path: path,
      name: p.basename(path),
      isDir: false,
      size: bytes.length,
      mTime: modified[path],
    );
  }

  @override
  Future<List<int>> read(
    String path, {
    void Function(int, int)? onProgress,
    dynamic cancelToken,
  }) async {
    final bytes = files[path];
    if (bytes == null) throw StateError('404 $path');
    return bytes;
  }

  @override
  Future<void> write(
    String path,
    Uint8List data, {
    void Function(int, int)? onProgress,
    dynamic cancelToken,
  }) async {
    files[path] = data;
    modified[path] = clock;
  }

  @override
  Future<void> rename(
    String oldPath,
    String newPath,
    bool overwrite, [
    dynamic cancelToken,
  ]) async {
    final bytes = files.remove(oldPath);
    if (bytes == null) throw StateError('404 $oldPath');
    files[newPath] = bytes;
    modified[newPath] = modified.remove(oldPath) ?? clock;
  }

  @override
  Future<void> remove(String path, [dynamic cancelToken]) async {
    files.remove(path);
    modified.remove(path);
  }
}
