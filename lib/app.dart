import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/app_providers.dart';
import 'core/session/app_session_controller.dart';
import 'core/sync/app_lifecycle_observer.dart';
import 'features/annotations/annotation_window.dart';
import 'features/exams/ui/exam_pdf_screen.dart';
import 'shared/router/app_router.dart';
import 'shared/theme/window_theme.dart';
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
    final theme = WindowTheme(
      ref.watch(systemThemeControllerProvider).state,
      ref.watch(themeModeProvider),
    );
    return SecurityActivityBoundary(
      onActivity: () => ref.read(appSessionProvider).registerActivity(),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Classi${const String.fromEnvironment('APP_SUFFIX')}',
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: appLocalizationDelegates(context),
        themeMode: theme.mode,
        theme: theme.light,
        darkTheme: theme.dark,
        routerConfig: router,
        builder: (context, child) {
          final routedChild = HeaderBarSync(
            followsDesktop: theme.followsDesktop,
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
