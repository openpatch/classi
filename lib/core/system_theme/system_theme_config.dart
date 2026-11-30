import 'dart:convert';

/// User configuration read from `$XDG_CONFIG_HOME/classi/config.json`
/// (falling back to `~/.config/classi/config.json`).
///
/// Example:
///
/// ```json
/// {
///   "theme": {
///     "source": "~/.config/hypr/active-theme.conf",
///     "mode": "auto",
///     "roles": { "primary": "mauve", "secondary": "lavender" },
///     "colors": { "mauve": "#ff8204" }
///   },
///   "font": {
///     "family": "JetBrainsMono Nerd Font",
///     "fallback": ["Noto Sans"],
///     "monospace": "JetBrainsMono Nerd Font",
///     "files": { "PixelartIcons": "~/.config/hypr/themes/mistral/PixelartIcons.ttf" }
///   }
/// }
/// ```
///
/// Pure Dart: no Flutter imports, so it can be unit-tested and reused.
class SystemThemeConfig {
  const SystemThemeConfig({this.theme, this.font});

  final ThemeSourceConfig? theme;
  final FontConfig? font;

  bool get isEmpty => theme == null && font == null;

  static const empty = SystemThemeConfig();

  /// Parses [source]; throws [FormatException] on invalid input.
  factory SystemThemeConfig.parse(String source) {
    if (source.trim().isEmpty) {
      return empty;
    }
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('config.json must contain a JSON object.');
    }
    return SystemThemeConfig(
      theme: switch (decoded['theme']) {
        final Map<String, dynamic> map => ThemeSourceConfig.fromJson(map),
        null => null,
        _ => throw const FormatException('"theme" must be an object.'),
      },
      font: switch (decoded['font']) {
        final Map<String, dynamic> map => FontConfig.fromJson(map),
        null => null,
        _ => throw const FormatException('"font" must be an object.'),
      },
    );
  }
}

enum ConfiguredThemeMode { auto, light, dark }

class ThemeSourceConfig {
  const ThemeSourceConfig({
    this.source,
    this.mode = ConfiguredThemeMode.auto,
    this.roles = const {},
    this.colors = const {},
  });

  /// Path to a palette file (`colors.conf`, `colors.css` or `.json`).
  final String? source;

  /// `auto` reads a `mode` file next to the source, then falls back to the
  /// luminance of the `base` color.
  final ConfiguredThemeMode mode;

  /// Material role -> palette color name, e.g. `primary: mauve`.
  final Map<String, String> roles;

  /// Palette color overrides (or a full palette when [source] is unset).
  final Map<String, String> colors;

  factory ThemeSourceConfig.fromJson(Map<String, dynamic> json) {
    final mode = json['mode'];
    return ThemeSourceConfig(
      source: _optionalString(json, 'source'),
      mode: switch (mode) {
        null || 'auto' => ConfiguredThemeMode.auto,
        'light' => ConfiguredThemeMode.light,
        'dark' => ConfiguredThemeMode.dark,
        _ => throw FormatException(
          '"theme.mode" must be "auto", "light" or "dark", got "$mode".',
        ),
      },
      roles: _stringMap(json, 'roles'),
      colors: _stringMap(json, 'colors'),
    );
  }
}

class FontConfig {
  const FontConfig({
    this.family,
    this.fallback = const [],
    this.monospace,
    this.files = const {},
  });

  final String? family;
  final List<String> fallback;
  final String? monospace;

  /// Font family name -> font file path, for fonts not installed system-wide.
  final Map<String, String> files;

  factory FontConfig.fromJson(Map<String, dynamic> json) {
    final fallback = json['fallback'];
    return FontConfig(
      family: _optionalString(json, 'family'),
      monospace: _optionalString(json, 'monospace'),
      fallback: switch (fallback) {
        null => const [],
        final String value => [value],
        final List<dynamic> list when list.every((e) => e is String) =>
          list.cast<String>(),
        _ => throw const FormatException(
          '"font.fallback" must be a string or a list of strings.',
        ),
      },
      files: _stringMap(json, 'files'),
    );
  }
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) return value.trim().isEmpty ? null : value;
  throw FormatException('"$key" must be a string.');
}

Map<String, String> _stringMap(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return const {};
  if (value is Map<String, dynamic> && value.values.every((v) => v is String)) {
    return value.cast<String, String>();
  }
  throw FormatException('"$key" must be an object of strings.');
}

/// Expands a leading `~` and `$VAR` / `${VAR}` references.
String expandPath(String path, Map<String, String> environment) {
  var result = path.replaceAllMapped(
    RegExp(r'\$\{(\w+)\}|\$(\w+)'),
    (match) => environment[match[1] ?? match[2]] ?? '',
  );
  final home = environment['HOME'];
  if (home != null && (result == '~' || result.startsWith('~/'))) {
    result = home + result.substring(1);
  }
  return result;
}
