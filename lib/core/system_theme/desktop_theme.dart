import 'system_theme_config.dart';
import 'system_theme_loader.dart';
import 'theme_palette.dart';

/// Accent colors of GNOME's `org.gnome.desktop.interface accent-color`, as
/// libadwaita draws them.
const adwaitaAccentColors = <String, int>{
  'blue': 0xFF3584E4,
  'teal': 0xFF2190A4,
  'green': 0xFF3A944A,
  'yellow': 0xFFC88800,
  'orange': 0xFFED5B00,
  'red': 0xFFE62D42,
  'pink': 0xFFD56199,
  'purple': 0xFF9141AC,
  'slate': 0xFF6F8396,
};

/// Appearance of the desktop the app runs on (the GTK theme on Linux). Used
/// for whatever `config.json` leaves undefined.
///
/// Pure Dart: the runner sends it as a plain map.
class DesktopTheme {
  const DesktopTheme({
    this.colors = const {},
    this.font,
    this.monospace,
    this.accent,
  });

  /// GTK named colors (`window_bg_color`, `theme_fg_color`, ...) as ARGB.
  final Map<String, int> colors;
  final String? font;
  final String? monospace;

  /// Accent the user picked in GNOME, e.g. `purple`.
  final String? accent;

  /// Material roles for [palette]'s color names.
  static const roles = <String, String>{
    'primary': 'accent',
    'secondary': 'accent',
    'tertiary': 'accent',
    'error': 'error',
  };

  factory DesktopTheme.fromMap(Map<Object?, Object?> map) {
    final colors = map['colors'];
    String? string(String key) {
      final value = map[key];
      return value is String && value.trim().isNotEmpty ? value : null;
    }

    return DesktopTheme(
      colors: {
        if (colors is Map)
          for (final entry in colors.entries)
            if (entry.key is String && entry.value is int)
              entry.key as String: entry.value as int,
      },
      font: string('font'),
      monospace: string('monospace'),
      accent: string('accent'),
    );
  }

  /// The theme's colors under the palette names [colorSchemeFromPalette]
  /// understands; null when the theme defines no background or text color.
  ThemePalette? get palette {
    final rawBase = colors['window_bg_color'] ?? colors['theme_bg_color'];
    final text = colors['window_fg_color'] ?? colors['theme_fg_color'];
    if (rawBase == null || text == null) return null;
    final base = rawBase | 0xFF000000;

    final result = <String, int>{'base': base};
    void put(String name, int? color) {
      if (color != null) result[name] = compositeOver(color, base);
    }

    put('text', text);
    put('mantle', colors['view_bg_color'] ?? colors['theme_base_color']);
    put('surface0', colors['card_bg_color']);
    put(
      'accent',
      adwaitaAccentColors[accent] ??
          colors['accent_bg_color'] ??
          colors['theme_selected_bg_color'],
    );
    put('error', colors['error_color']);
    return ThemePalette(result);
  }

  @override
  bool operator ==(Object other) =>
      other is DesktopTheme &&
      other.font == font &&
      other.monospace == monospace &&
      other.accent == accent &&
      other.colors.length == colors.length &&
      colors.entries.every((e) => other.colors[e.key] == e.value);

  @override
  int get hashCode => Object.hash(
    font,
    monospace,
    accent,
    Object.hashAllUnordered(
      colors.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

/// [top] (ARGB, possibly translucent) painted over the opaque [bottom].
int compositeOver(int top, int bottom) {
  final alpha = (top >> 24 & 0xFF) / 255;
  int mix(int shift) {
    final t = top >> shift & 0xFF;
    final b = bottom >> shift & 0xFF;
    return (t * alpha + b * (1 - alpha)).round();
  }

  return 0xFF000000 | mix(16) << 16 | mix(8) << 8 | mix(0);
}

extension DesktopFallback on LoadedSystemTheme {
  /// This config theme, with [desktop] filling in the palette when the
  /// config defines none and each font field the config leaves unset.
  LoadedSystemTheme withDesktopFallback(DesktopTheme? desktop) {
    if (desktop == null) return this;
    final desktopPalette = palette == null ? desktop.palette : null;
    final configFont = font;
    final family = configFont?.family ?? desktop.font;
    final monospace = configFont?.monospace ?? desktop.monospace;
    return LoadedSystemTheme(
      palette: palette ?? desktopPalette,
      isDark: desktopPalette == null
          ? isDark
          : relativeLuminance(desktopPalette['base']!) < 0.5,
      roles: desktopPalette == null ? roles : DesktopTheme.roles,
      font: family == null && monospace == null
          ? configFont
          : FontConfig(
              family: family,
              fallback: configFont?.fallback ?? const [],
              monospace: monospace,
              files: configFont?.files ?? const {},
            ),
      paletteFromDesktop: desktopPalette != null,
      watchedFiles: watchedFiles,
      errors: errors,
    );
  }
}
