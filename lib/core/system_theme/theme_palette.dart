import 'dart:convert';

/// A named color palette (Catppuccin-style role names such as `base`,
/// `surface0`, `text`, `mauve`) parsed from a desktop theme file.
///
/// Colors are stored as opaque ARGB ints so this stays Flutter-free.
class ThemePalette {
  const ThemePalette(this.colors);

  final Map<String, int> colors;

  int? operator [](String name) => colors[name];

  bool get isUsable => colors.containsKey('base') && colors.containsKey('text');

  ThemePalette merge(Map<String, int> overrides) =>
      ThemePalette({...colors, ...overrides});

  /// Parses by file extension; unknown extensions try every format.
  static ThemePalette parse(String content, {String? fileName}) {
    final lower = fileName?.toLowerCase() ?? '';
    if (lower.endsWith('.json')) return ThemePalette(_parseJson(content));
    if (lower.endsWith('.css')) return ThemePalette(_parseCss(content));
    if (lower.endsWith('.conf') || lower.endsWith('.lua')) {
      return ThemePalette(_parseAssignments(content));
    }
    for (final parser in [_parseAssignments, _parseCss, _parseJson]) {
      try {
        final colors = parser(content);
        if (colors.isNotEmpty) return ThemePalette(colors);
      } on FormatException {
        // try the next format
      }
    }
    return const ThemePalette({});
  }

  /// Hyprland `$name = rgb(ff8204)` / `rgba(ff8204ff)` / `0xffff8204`, and
  /// Lua `name = "#ff8204"`. Kitty-style `name #ff8204` is accepted too.
  static Map<String, int> _parseAssignments(String content) {
    final result = <String, int>{};
    final pattern = RegExp(
      r'^\s*(?:local\s+)?\$?([A-Za-z_][\w-]*)\s*(?:=|\s)\s*(.+?)\s*[,;]?\s*$',
    );
    for (final line in const LineSplitter().convert(content)) {
      final trimmed = line.trimLeft();
      if (trimmed.startsWith('#') || trimmed.startsWith('--')) continue;
      final match = pattern.firstMatch(line);
      if (match == null) continue;
      final color = parseColor(match[2]!);
      if (color != null) result[match[1]!] = color;
    }
    return result;
  }

  /// GTK `@define-color name #ff8204;` and CSS custom properties
  /// `--name: #ff8204;`.
  static Map<String, int> _parseCss(String content) {
    final result = <String, int>{};
    final pattern = RegExp(
      r'(?:@define-color\s+([\w-]+)\s+|--([\w-]+)\s*:\s*)([^;]+);',
    );
    for (final match in pattern.allMatches(content)) {
      final color = parseColor(match[3]!);
      if (color != null) result[match[1] ?? match[2]!] = color;
    }
    return result;
  }

  /// `{"base": "#101013", ...}`, optionally nested under `"colors"`.
  static Map<String, int> _parseJson(String content) {
    final decoded = jsonDecode(content);
    final map = decoded is Map && decoded['colors'] is Map
        ? decoded['colors'] as Map
        : decoded;
    if (map is! Map) throw const FormatException('Expected a JSON object.');
    final result = <String, int>{};
    map.forEach((key, value) {
      if (key is String && value is String) {
        final color = parseColor(value);
        if (color != null) result[key] = color;
      }
    });
    return result;
  }
}

/// Parses `#rgb`, `#rrggbb`, `#rrggbbaa`, `rgb(rrggbb)`, `rgba(rrggbbaa)`,
/// `rgb(r, g, b)`, `0xAARRGGBB` and bare `rrggbb` into an ARGB int.
int? parseColor(String raw) {
  var value = raw.trim();
  if (value.length >= 2 &&
      (value.startsWith('"') || value.startsWith("'")) &&
      value.endsWith(value[0])) {
    value = value.substring(1, value.length - 1).trim();
  }

  final functional = RegExp(
    r'^rgba?\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})\s*(?:,\s*([\d.]+)\s*)?\)$',
  ).firstMatch(value);
  if (functional != null) {
    final r = int.parse(functional[1]!);
    final g = int.parse(functional[2]!);
    final b = int.parse(functional[3]!);
    if (r > 255 || g > 255 || b > 255) return null;
    final alphaRaw = functional[4];
    final a = alphaRaw == null
        ? 255
        : (double.parse(alphaRaw).clamp(0, 1) * 255).round();
    return (a << 24) | (r << 16) | (g << 8) | b;
  }

  final wrapped = RegExp(r'^rgba?\(\s*([0-9a-fA-F]+)\s*\)$').firstMatch(value);
  if (wrapped != null) {
    value = wrapped[1]!;
  } else if (value.startsWith('#')) {
    value = value.substring(1);
  } else if (value.startsWith('0x') || value.startsWith('0X')) {
    final hex = value.substring(2);
    if (hex.length != 8) return null;
    return int.tryParse(hex, radix: 16);
  } else if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(value)) {
    return null;
  }

  if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(value)) return null;
  switch (value.length) {
    case 3:
      final expanded = value.split('').map((c) => '$c$c').join();
      return 0xFF000000 | int.parse(expanded, radix: 16);
    case 6:
      return 0xFF000000 | int.parse(value, radix: 16);
    case 8:
      final rgba = int.parse(value, radix: 16);
      return ((rgba & 0xFF) << 24) | (rgba >> 8);
    default:
      return null;
  }
}
