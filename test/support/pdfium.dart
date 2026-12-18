import 'dart:io';

import 'package:pdfrx/pdfrx.dart';

/// Initializes pdfrx for widget tests.
///
/// `flutter test` runs pdfium_dart's build hook, which downloads PDFium into
/// `.dart_tool/hooks_runner`, but does not tell the test process where the
/// library is. Without this, PDFium only loads where a previous app build left
/// a copy behind, so the tests pass locally and fail in a fresh checkout.
/// `PDFIUM_PATH` overrides the lookup.
Future<void> initPdfrxForTest(String cacheDirectory) async {
  Pdfrx.cacheDirectoryPath = cacheDirectory;
  Pdfrx.pdfiumModulePath ??= _pdfiumPath();
  await pdfrxFlutterInitialize();
}

String? _pdfiumPath() {
  final override = Platform.environment['PDFIUM_PATH'];
  if (override != null && File(override).existsSync()) return override;
  final (platform, name) = Platform.isWindows
      ? ('win', 'pdfium.dll')
      : Platform.isMacOS
      ? ('mac', 'libpdfium.dylib')
      : ('linux', 'libpdfium.so');
  final builds = Directory('.dart_tool/hooks_runner/shared/pdfium_dart/build');
  if (!builds.existsSync()) return null;
  for (final entity in builds.listSync(recursive: true)) {
    if (entity is File &&
        entity.uri.pathSegments.last == name &&
        entity.parent.uri.pathSegments.reversed
            .skip(1)
            .first
            .startsWith('$platform-')) {
      return entity.absolute.path;
    }
  }
  return null;
}
