import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'app.dart';
import 'features/annotations/annotation_window.dart';
import 'features/exams/ui/exam_pdf_screen.dart';
import 'shared/widgets/app_updater.dart';
import 'shared/windows/desktop_window.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (isDesktopPlatform) {
    await windowManager.ensureInitialized();
    if (Platform.environment[DesktopWindow.roleKey] == 'annotation') {
      await runAnnotationWindow();
      return;
    }
    if (Platform.environment[DesktopWindow.roleKey] == 'exam') {
      await runExamPreview();
      return;
    }
  }

  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('de')],
      fallbackLocale: const Locale('en'),
      path: 'assets/translations',
      child: const ProviderScope(child: ClassiApp()),
    ),
  );
}
