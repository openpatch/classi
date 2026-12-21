import 'dart:io';
import 'dart:math' as math;

import 'package:path/path.dart' as p;

import 'system_theme_config.dart';
import 'theme_palette.dart';

/// Result of reading `config.json` plus the palette file it points to.
class LoadedSystemTheme {
  const LoadedSystemTheme({
    this.palette,
    this.isDark,
    this.roles = const {},
    this.font,
    this.paletteFromDesktop = false,
    this.watchedFiles = const {},
    this.errors = const [],
  });

  /// Null when no usable palette is configured; the built-in theme is used.
  final ThemePalette? palette;

  /// Brightness of [palette]; null when [palette] is null.
  final bool? isDark;
  final Map<String, String> roles;
  final FontConfig? font;

  /// Whether [palette] is the desktop's (GTK) theme rather than one defined
  /// in `config.json`.
  final bool paletteFromDesktop;

  /// Files whose change should trigger a reload (unresolved and resolved
  /// paths, so swapping a symlink is noticed).
  final Set<String> watchedFiles;
  final List<String> errors;

  static const none = LoadedSystemTheme();

  /// This theme with the built-in colors, keeping font and diagnostics.
  LoadedSystemTheme withoutPalette() =>
      LoadedSystemTheme(font: font, watchedFiles: watchedFiles, errors: errors);
}

/// Reads the user config from disk. Pure Dart (dart:io only).
class SystemThemeLoader {
  SystemThemeLoader({Map<String, String>? environment, String? configPath})
    : _environment = environment ?? Platform.environment,
      _configPathOverride = configPath;

  final Map<String, String> _environment;
  final String? _configPathOverride;

  String get configPath {
    final override = _configPathOverride;
    if (override != null) return override;
    final xdg = _environment['XDG_CONFIG_HOME'];
    final base = (xdg != null && xdg.isNotEmpty)
        ? xdg
        : p.join(_environment['HOME'] ?? '', '.config');
    return p.join(base, 'classi', 'config.json');
  }

  String expand(String path) => expandPath(path, _environment);

  Future<LoadedSystemTheme> load() async {
    final watched = <String>{configPath};
    final errors = <String>[];

    final configFile = File(configPath);
    if (!await configFile.exists()) {
      return LoadedSystemTheme(watchedFiles: watched);
    }

    final SystemThemeConfig config;
    try {
      config = SystemThemeConfig.parse(await configFile.readAsString());
    } on FormatException catch (error) {
      return LoadedSystemTheme(
        watchedFiles: watched,
        errors: ['$configPath: ${error.message}'],
      );
    }

    final font = config.font == null
        ? null
        : FontConfig(
            family: config.font!.family,
            fallback: config.font!.fallback,
            monospace: config.font!.monospace,
            files: {
              for (final entry in config.font!.files.entries)
                entry.key: expand(entry.value),
            },
          );

    final themeConfig = config.theme;
    if (themeConfig == null) {
      return LoadedSystemTheme(font: font, watchedFiles: watched);
    }

    var palette = const ThemePalette({});
    String? resolvedSource;
    final source = themeConfig.source;
    if (source != null) {
      final sourcePath = expand(source);
      watched.add(sourcePath);
      try {
        resolvedSource = await File(sourcePath).resolveSymbolicLinks();
        watched
          ..add(resolvedSource)
          ..add(p.join(p.dirname(resolvedSource), 'mode'));
        palette = ThemePalette.parse(
          await File(resolvedSource).readAsString(),
          fileName: resolvedSource,
        );
      } on FileSystemException catch (error) {
        errors.add('$sourcePath: ${error.message}');
      }
    }

    final overrides = <String, int>{};
    for (final entry in themeConfig.colors.entries) {
      final color = parseColor(entry.value);
      if (color == null) {
        errors.add('theme.colors.${entry.key}: invalid color "${entry.value}"');
      } else {
        overrides[entry.key] = color;
      }
    }
    palette = palette.merge(overrides);

    if (!palette.isUsable) {
      errors.add(
        'Theme palette needs at least "base" and "text" colors; '
        'using the built-in theme.',
      );
      return LoadedSystemTheme(
        font: font,
        watchedFiles: watched,
        errors: errors,
      );
    }

    return LoadedSystemTheme(
      palette: palette,
      isDark: await _resolveIsDark(themeConfig.mode, resolvedSource, palette),
      roles: themeConfig.roles,
      font: font,
      watchedFiles: watched,
      errors: errors,
    );
  }

  Future<bool> _resolveIsDark(
    ConfiguredThemeMode mode,
    String? resolvedSource,
    ThemePalette palette,
  ) async {
    switch (mode) {
      case ConfiguredThemeMode.dark:
        return true;
      case ConfiguredThemeMode.light:
        return false;
      case ConfiguredThemeMode.auto:
        if (resolvedSource != null) {
          final modeFile = File(p.join(p.dirname(resolvedSource), 'mode'));
          if (await modeFile.exists()) {
            final value = (await modeFile.readAsString()).trim().toLowerCase();
            if (value == 'dark') return true;
            if (value == 'light') return false;
          }
        }
        return relativeLuminance(palette['base']!) < 0.5;
    }
  }
}

/// WCAG relative luminance of an ARGB color.
double relativeLuminance(int argb) {
  double channel(int value) {
    final c = value / 255;
    return c <= 0.03928
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel((argb >> 16) & 0xFF) +
      0.7152 * channel((argb >> 8) & 0xFF) +
      0.0722 * channel(argb & 0xFF);
}
