import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Opens a save dialog and writes [bytes] to the location the user picks.
///
/// [extensions] (without a leading dot) filter the dialog on desktop and are
/// enforced on the chosen name on macOS and Windows. Returns the [Uri] of the
/// saved file, or `null` if the user cancelled.
Future<Uri?> saveBytesWithDialog({
  required String fileName,
  required Uint8List bytes,
  List<String>? extensions,
  String mimeType = 'application/octet-stream',
}) {
  return FilePicker.saveFile(
    fileName: fileName,
    bytes: bytes,
    mimeType: mimeType,
    darwinOptions: DarwinOptions(saveExtensions: extensions),
    windowsOptions: WindowsOptions(saveExtensions: extensions),
    linuxOptions: LinuxOptions(saveExtensions: extensions),
  );
}

/// Opens a folder picker and returns the chosen folder's local path, or
/// `null` if the user cancelled.
///
/// For desktop flows that work with real file system paths. On Android the
/// picker returns a `content://` tree URI that has no path, so this throws an
/// [UnsupportedError] there instead of handing back something unusable.
Future<String?> pickDirectoryPath({
  String? dialogTitle,
  String? initialDirectory,
}) async {
  final uri = await FilePicker.pickDirectory(
    dialogTitle: dialogTitle,
    initialDirectory: initialDirectory,
  );
  if (uri == null) return null;
  if (uri.scheme != 'file') {
    throw UnsupportedError('Picked folder has no local path: $uri');
  }
  return uri.toFilePath();
}
