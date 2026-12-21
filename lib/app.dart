import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/app_providers.dart';
import 'core/session/app_session_controller.dart';
import 'core/sync/app_lifecycle_observer.dart';
import 'core/system_theme/system_theme_loader.dart';
import 'features/annotations/annotation_window.dart';
import 'features/exams/ui/exam_pdf_screen.dart';
import 'shared/router/app_router.dart';
import 'shared/theme/app_ui.dart';
import 'shared/theme/system_color_scheme.dart';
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
        theme: _buildTheme(Brightness.light, systemTheme),
        darkTheme: _buildTheme(Brightness.dark, systemTheme),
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

  ThemeData _buildTheme(Brightness brightness, LoadedSystemTheme system) {
    const baseColor = Color(0xFF017460); // OpenPatch Green

    final palette = system.palette;
    final colorScheme = palette == null
        ? ColorScheme.fromSeed(seedColor: baseColor, brightness: brightness)
        : colorSchemeFromPalette(
            palette,
            brightness: brightness,
            roles: system.roles,
          );
    final font = system.font;
    final outlineSide = BorderSide(
      color: colorScheme.outlineVariant.withValues(alpha: 0.75),
    );
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.large),
      borderSide: outlineSide,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: font?.family,
      fontFamilyFallback: font?.fallback.isEmpty ?? true
          ? null
          : font!.fallback,
      extensions: [AppFontFamilies(monospace: font?.monospace ?? 'monospace')],
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xLarge),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.7,
        ),
        selectedColor: colorScheme.secondaryContainer,
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.small,
          vertical: AppSpacing.xSmall,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.large,
          vertical: AppSpacing.large,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: colorScheme.secondaryContainer,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.large,
            vertical: AppSpacing.medium,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.medium),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.large,
            vertical: AppSpacing.medium,
          ),
          side: outlineSide,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.medium),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.medium,
            vertical: AppSpacing.medium,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.medium),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: AppSpacing.medium,
              vertical: AppSpacing.medium,
            ),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.medium),
            ),
          ),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.small),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xLarge),
        ),
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        space: AppSpacing.large,
        thickness: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.large),
        ),
      ),
    );
  }
}
