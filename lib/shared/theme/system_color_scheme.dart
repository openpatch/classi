import 'package:material_ui/material_ui.dart';

import '../../core/system_theme/theme_palette.dart';

/// Default palette color for each Material role (Catppuccin naming, which
/// the Hyprland themes share).
const defaultPaletteRoles = <String, String>{
  'primary': 'mauve',
  'secondary': 'lavender',
  'tertiary': 'teal',
  'error': 'red',
};

/// Builds a [ColorScheme] that uses the palette's exact colors instead of
/// tonal colors derived from a seed.
ColorScheme colorSchemeFromPalette(
  ThemePalette palette, {
  required Brightness brightness,
  Map<String, String> roles = const {},
}) {
  Color? named(String name) {
    final value = palette[name];
    return value == null ? null : Color(value);
  }

  Color? role(String roleName) {
    final paletteName = roles[roleName] ?? defaultPaletteRoles[roleName];
    return paletteName == null ? null : named(paletteName);
  }

  final base = named('base')!;
  final text = named('text')!;
  final mantle = named('mantle') ?? base;
  final crust = named('crust') ?? mantle;
  final surface0 = named('surface0') ?? Color.lerp(base, text, 0.08)!;
  final surface1 = named('surface1') ?? Color.lerp(base, text, 0.14)!;
  final surface2 = named('surface2') ?? Color.lerp(base, text, 0.2)!;
  final subtext = named('subtext0') ?? named('subtext1') ?? text;
  final outline = named('overlay0') ?? Color.lerp(base, text, 0.4)!;

  final primary = role('primary') ?? text;
  final secondary = role('secondary') ?? primary;
  final tertiary = role('tertiary') ?? secondary;
  final error = role('error') ?? const Color(0xFFE53935);

  Color onColor(Color background) {
    final dark = brightness == Brightness.dark ? crust : text;
    final light = brightness == Brightness.dark ? text : base;
    return _contrast(background, dark) >= _contrast(background, light)
        ? dark
        : light;
  }

  Color container(Color accent) => Color.lerp(base, accent, 0.3)!;

  final seeded = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: brightness,
  );

  return seeded.copyWith(
    primary: primary,
    onPrimary: onColor(primary),
    primaryContainer: container(primary),
    onPrimaryContainer: text,
    secondary: secondary,
    onSecondary: onColor(secondary),
    secondaryContainer: container(secondary),
    onSecondaryContainer: text,
    tertiary: tertiary,
    onTertiary: onColor(tertiary),
    tertiaryContainer: container(tertiary),
    onTertiaryContainer: text,
    error: error,
    onError: onColor(error),
    errorContainer: container(error),
    onErrorContainer: text,
    surface: base,
    onSurface: text,
    onSurfaceVariant: subtext,
    surfaceDim: mantle,
    surfaceBright: surface1,
    surfaceContainerLowest: crust,
    surfaceContainerLow: mantle,
    surfaceContainer: surface0,
    surfaceContainerHigh: surface1,
    surfaceContainerHighest: surface2,
    outline: outline,
    outlineVariant: surface2,
    inverseSurface: text,
    onInverseSurface: base,
    inversePrimary: Color.lerp(primary, base, 0.4),
    surfaceTint: primary,
  );
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Font families that are not part of [TextTheme], configurable through
/// `config.json`.
@immutable
class AppFontFamilies extends ThemeExtension<AppFontFamilies> {
  const AppFontFamilies({this.monospace = 'monospace'});

  final String monospace;

  static AppFontFamilies of(BuildContext context) =>
      Theme.of(context).extension<AppFontFamilies>() ?? const AppFontFamilies();

  @override
  AppFontFamilies copyWith({String? monospace}) =>
      AppFontFamilies(monospace: monospace ?? this.monospace);

  @override
  AppFontFamilies lerp(AppFontFamilies? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}
