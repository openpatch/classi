import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';

/// Decode in the widget test's own isolate. AssetBundle.loadString offloads
/// assets of 50 KiB or more, which pumpAndSettle cannot wait for in fake time.
class TestTranslationLoader extends RootBundleAssetLoader {
  const TestTranslationLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async {
    final data = await rootBundle.load(getLocalePath(path, locale));
    return jsonDecode(utf8.decode(Uint8List.sublistView(data)))
        as Map<String, dynamic>;
  }
}
