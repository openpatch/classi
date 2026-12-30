import 'package:material_ui/material_ui.dart';

import '../../core/system_theme/system_theme_controller.dart';
import '../../core/system_theme/system_theme_loader.dart';
import '../widgets/header_bar_sync.dart';
import 'app_theme.dart';

/// The themes for a window, from the desktop's or configured colors and the
/// mode chosen in Classi.
class WindowTheme {
  factory WindowTheme(LoadedSystemTheme system, ThemeMode chosen) {
    // The GTK theme's colors only apply while the chosen mode agrees with it.
    if (system.paletteFromDesktop &&
        chosen != ThemeMode.system &&
        (chosen == ThemeMode.dark) != system.isDark) {
      system = system.withoutPalette();
    }
    return WindowTheme._(
      light: buildAppTheme(Brightness.light, system),
      dark: buildAppTheme(Brightness.dark, system),
      mode: switch (system.isDark) {
        null => chosen,
        true => ThemeMode.dark,
        false => ThemeMode.light,
      },
      followsDesktop: system.paletteFromDesktop,
    );
  }

  const WindowTheme._({
    required this.light,
    required this.dark,
    required this.mode,
    required this.followsDesktop,
  });

  final ThemeData light;
  final ThemeData dark;
  final ThemeMode mode;

  /// Whether the native title bar already matches the colors.
  final bool followsDesktop;
}

/// Gives a separate window the look of the main one. Such a window is its
/// own process without the settings, so the main window hands over the
/// chosen [mode].
class SeparateWindowTheme extends StatefulWidget {
  const SeparateWindowTheme({
    required this.mode,
    required this.builder,
    this.controller,
    super.key,
  });

  /// The name of a [ThemeMode].
  final Object? mode;

  /// Builds the app with the theme. The second argument belongs around the
  /// app's content and colors the title bar.
  final Widget Function(
    BuildContext context,
    WindowTheme theme,
    Widget Function(Widget child) frame,
  )
  builder;
  final SystemThemeController? controller;

  @override
  State<SeparateWindowTheme> createState() => _SeparateWindowThemeState();
}

class _SeparateWindowThemeState extends State<SeparateWindowTheme> {
  late final _controller = widget.controller ?? SystemThemeController();

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _controller.initialize();
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final theme = WindowTheme(
        _controller.state,
        ThemeMode.values.asNameMap()[widget.mode] ?? ThemeMode.system,
      );
      return widget.builder(
        context,
        theme,
        (child) =>
            HeaderBarSync(followsDesktop: theme.followsDesktop, child: child),
      );
    },
  );
}
