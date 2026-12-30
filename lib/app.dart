import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/app_providers.dart';
import 'core/session/app_session_controller.dart';
import 'core/sync/app_lifecycle_observer.dart';
import 'features/annotations/annotation_window.dart';
import 'features/exams/ui/exam_pdf_screen.dart';
import 'shared/router/app_router.dart';
import 'shared/theme/app_theme.dart';
import 'shared/widgets/app_updater.dart';
import 'shared/widgets/header_bar_sync.dart';
import 'shared/widgets/material_compat.dart';
import 'shared/widgets/security_activity_boundary.dart';

class ClassiApp extends ConsumerStatefulWidget {
  const ClassiApp({super.key});

  @override
  ConsumerState<ClassiApp> createState() => _ClassiAppState();
}

class _ClassiAppState extends ConsumerState<ClassiApp> {
  late final AppLifecycleObserver _observer;

  @override
  void initState() {
    super.initState();
    _observer = AppLifecycleObserver(
      onResumed: () => ref.read(appSessionProvider).handleAppResumed(),
      onBackgrounded: () =>
          ref.read(appSessionProvider).handleAppBackgrounded(),
    );
    WidgetsBinding.instance.addObserver(_observer);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_observer);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(appSessionProvider.select((s) => (s.status, s.databasePath)), (
      previous,
      next,
    ) {
      if (next.$1 != AppSessionStatus.ready || previous?.$2 != next.$2) {
        ref.read(examWindowProvider).close();
        ref.read(annotationWindowProvider).close();
      }
    });
    final router = ref.watch(routerProvider);
    final userThemeMode = ref.watch(themeModeProvider);
    var systemTheme = ref.watch(systemThemeControllerProvider).state;
    // The GTK theme's colors only apply while the chosen mode agrees with it.
    if (systemTheme.paletteFromDesktop &&
        userThemeMode != ThemeMode.system &&
        (userThemeMode == ThemeMode.dark) != systemTheme.isDark) {
      systemTheme = systemTheme.withoutPalette();
    }
    final paletteIsDark = systemTheme.isDark;
    final themeMode = paletteIsDark == null
        ? userThemeMode
        : (paletteIsDark ? ThemeMode.dark : ThemeMode.light);
    return SecurityActivityBoundary(
      onActivity: () => ref.read(appSessionProvider).registerActivity(),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Classi${const String.fromEnvironment('APP_SUFFIX')}',
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: appLocalizationDelegates(context),
        themeMode: themeMode,
        theme: buildAppTheme(Brightness.light, systemTheme),
        darkTheme: buildAppTheme(Brightness.dark, systemTheme),
        routerConfig: router,
        builder: (context, child) {
          final routedChild = HeaderBarSync(
            followsDesktop: systemTheme.paletteFromDesktop,
            child: BoardControls(child: child ?? const SizedBox.shrink()),
          );
          return legacyMaterialBridge(
            supportsSelfUpdate ? AppUpdater(child: routedChild) : routedChild,
          );
        },
      ),
    );
  }
}
