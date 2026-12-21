import 'dart:io';

import 'package:classi/core/system_theme/desktop_theme.dart';
import 'package:classi/core/system_theme/system_theme_config.dart';
import 'package:classi/core/system_theme/system_theme_loader.dart';
import 'package:classi/core/system_theme/theme_palette.dart';
import 'package:classi/shared/theme/system_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const _hyprConf = r'''
$rosewater = rgb(f2f1e8)
$rosewaterAlpha = f2f1e8

$mauve = rgb(ff8204)
$red = rgb(e61300)
$lavender = rgba(b9daffff)
$text = rgb(f2f1e8)
$subtext0 = rgb(cdcbc1)
$overlay0 = rgb(55555e)
$surface2 = rgb(36363d)
$surface1 = rgb(26262b)
$surface0 = rgb(1c1c20)
$base = rgb(101013)
$mantle = rgb(0c0c0e)
$crust = rgb(08080a)
''';

const _gtkCss = '''
/* comment */
@define-color mauve #cba6f7;
@define-color base #1e1e2e;
@define-color text #cdd6f4;
window#waybar { color: @text; }
''';

const _lua = '''
local mauve = "rgb(ff8204)"
local base = "#101013"
local text = "f2f1e8"
''';

void main() {
  group('parseColor', () {
    test('accepts common notations', () {
      expect(parseColor('#ff8204'), 0xFFFF8204);
      expect(parseColor('#f80'), 0xFFFF8800);
      expect(parseColor('#ff820480'), 0x80FF8204);
      expect(parseColor('rgb(ff8204)'), 0xFFFF8204);
      expect(parseColor('rgba(ff820480)'), 0x80FF8204);
      expect(parseColor('rgb(255, 130, 4)'), 0xFFFF8204);
      expect(parseColor('0x80ff8204'), 0x80FF8204);
      expect(parseColor('"#ff8204"'), 0xFFFF8204);
      expect(parseColor('ff8204'), 0xFFFF8204);
    });

    test('rejects non-colors', () {
      expect(parseColor('mauve'), isNull);
      expect(parseColor('#12345'), isNull);
      expect(parseColor('1.5'), isNull);
    });
  });

  group('ThemePalette.parse', () {
    test('reads Hyprland colors.conf', () {
      final palette = ThemePalette.parse(_hyprConf, fileName: 'colors.conf');
      expect(palette['mauve'], 0xFFFF8204);
      expect(palette['lavender'], 0xFFB9DAFF);
      expect(palette['base'], 0xFF101013);
      expect(palette.isUsable, isTrue);
    });

    test('reads GTK colors.css', () {
      final palette = ThemePalette.parse(_gtkCss, fileName: 'colors.css');
      expect(palette.colors, {
        'mauve': 0xFFCBA6F7,
        'base': 0xFF1E1E2E,
        'text': 0xFFCDD6F4,
      });
    });

    test('reads Lua and JSON', () {
      expect(
        ThemePalette.parse(_lua, fileName: 'colors.lua')['text'],
        0xFFF2F1E8,
      );
      expect(
        ThemePalette.parse(
          '{"colors": {"base": "#000000"}}',
          fileName: 'x.json',
        ).colors,
        {'base': 0xFF000000},
      );
    });

    test('sniffs format without extension', () {
      expect(ThemePalette.parse(_gtkCss)['mauve'], 0xFFCBA6F7);
      expect(ThemePalette.parse(_hyprConf)['red'], 0xFFE61300);
    });
  });

  group('SystemThemeConfig', () {
    test('parses theme and font', () {
      final config = SystemThemeConfig.parse('''
        {
          "theme": {"source": "~/x.conf", "mode": "light",
                    "roles": {"primary": "peach"}, "colors": {"base": "#fff"}},
          "font": {"family": "Inter", "fallback": "Noto Sans",
                   "monospace": "JetBrains Mono"}
        }
      ''');
      expect(config.theme!.source, '~/x.conf');
      expect(config.theme!.mode, ConfiguredThemeMode.light);
      expect(config.theme!.roles, {'primary': 'peach'});
      expect(config.font!.fallback, ['Noto Sans']);
      expect(config.font!.monospace, 'JetBrains Mono');
    });

    test('rejects invalid mode', () {
      expect(
        () => SystemThemeConfig.parse('{"theme": {"mode": "dim"}}'),
        throwsFormatException,
      );
    });

    test('expandPath', () {
      final env = {'HOME': '/home/u', 'XDG_CONFIG_HOME': '/cfg'};
      expect(expandPath('~/a', env), '/home/u/a');
      expect(expandPath(r'$XDG_CONFIG_HOME/hypr', env), '/cfg/hypr');
      expect(expandPath(r'${HOME}/b', env), '/home/u/b');
    });
  });

  group('SystemThemeLoader', () {
    late Directory root;
    late SystemThemeLoader loader;

    setUp(() {
      root = Directory.systemTemp.createTempSync('classi_theme_');
      loader = SystemThemeLoader(
        environment: {'HOME': root.path, 'XDG_CONFIG_HOME': root.path},
      );
    });

    tearDown(() => root.deleteSync(recursive: true));

    void write(String relative, String content) {
      File(p.join(root.path, relative))
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
    }

    test('no config yields the built-in theme', () async {
      final theme = await loader.load();
      expect(theme.palette, isNull);
      expect(theme.watchedFiles, contains(loader.configPath));
    });

    test('follows the active-theme symlink and reads its mode file', () async {
      write('hypr/themes/dark/colors.conf', _hyprConf);
      write('hypr/themes/dark/mode', 'dark\n');
      write('hypr/themes/light/colors.conf', r'''
$base = rgb(eff1f5)
$text = rgb(4c4f69)
''');
      write('hypr/themes/light/mode', 'light\n');
      final link = Link(p.join(root.path, 'hypr', 'active-theme.conf'))
        ..createSync(p.join(root.path, 'hypr/themes/dark/colors.conf'));
      write(
        'classi/config.json',
        '{"theme": {"source": "~/hypr/active-theme.conf"},'
            ' "font": {"family": "Inter"}}',
      );

      var theme = await loader.load();
      expect(theme.errors, isEmpty);
      expect(theme.isDark, isTrue);
      expect(theme.palette!['mauve'], 0xFFFF8204);
      expect(theme.font!.family, 'Inter');
      expect(theme.watchedFiles, contains(link.path));

      link.updateSync(p.join(root.path, 'hypr/themes/light/colors.conf'));
      theme = await loader.load();
      expect(theme.isDark, isFalse);
      expect(theme.palette!['base'], 0xFFEFF1F5);
    });

    test('inline colors work without a source and infer brightness', () async {
      write(
        'classi/config.json',
        '{"theme": {"colors": {"base": "#fafafa", "text": "#111111"}}}',
      );
      final theme = await loader.load();
      expect(theme.isDark, isFalse);
    });

    test('reports invalid config and incomplete palettes', () async {
      write('classi/config.json', '{"theme": {"source": "~/missing.conf"}}');
      final theme = await loader.load();
      expect(theme.palette, isNull);
      expect(theme.errors, isNotEmpty);

      write('classi/config.json', '{nope');
      expect((await loader.load()).errors.single, contains('config.json'));
    });
  });

  group('colorSchemeFromPalette', () {
    test('uses the exact palette colors', () {
      final palette = ThemePalette.parse(_hyprConf, fileName: 'colors.conf');
      final scheme = colorSchemeFromPalette(
        palette,
        brightness: Brightness.dark,
      );
      expect(scheme.primary, const Color(0xFFFF8204));
      expect(scheme.onPrimary, const Color(0xFF08080A));
      expect(scheme.secondary, const Color(0xFFB9DAFF));
      expect(scheme.error, const Color(0xFFE61300));
      expect(scheme.surface, const Color(0xFF101013));
      expect(scheme.onSurface, const Color(0xFFF2F1E8));
      expect(scheme.surfaceContainerHighest, const Color(0xFF36363D));
      expect(scheme.outline, const Color(0xFF55555E));
    });

    test('roles can be remapped', () {
      final palette = ThemePalette.parse(_hyprConf, fileName: 'colors.conf');
      final scheme = colorSchemeFromPalette(
        palette,
        brightness: Brightness.dark,
        roles: {'primary': 'red'},
      );
      expect(scheme.primary, const Color(0xFFE61300));
    });
  });

  group('DesktopTheme', () {
    const adwDark = DesktopTheme(
      colors: {
        'window_bg_color': 0xFF222226,
        'window_fg_color': 0xFFFFFFFF,
        'view_bg_color': 0xFF1D1D20,
        'card_bg_color': 0x14FFFFFF,
        'accent_bg_color': 0xFF3584E4,
        'error_color': 0xFFFF938C,
      },
      font: 'Adwaita Sans',
      monospace: 'Adwaita Mono',
    );

    test('parses the runner map', () {
      final theme = DesktopTheme.fromMap({
        'colors': {'theme_bg_color': 0xFFFAFAFA, 'theme_fg_color': 1, 'x': 'y'},
        'font': 'Cantarell',
        'accent': 'purple',
        'monospace': '',
      });
      expect(theme.colors, {'theme_bg_color': 0xFFFAFAFA, 'theme_fg_color': 1});
      expect(theme.font, 'Cantarell');
      expect(theme.monospace, isNull);
      expect(theme.accent, 'purple');
    });

    test('maps GTK colors to palette names', () {
      final palette = adwDark.palette!;
      expect(palette['base'], 0xFF222226);
      expect(palette['text'], 0xFFFFFFFF);
      expect(palette['mantle'], 0xFF1D1D20);
      expect(palette['surface0'], compositeOver(0x14FFFFFF, 0xFF222226));
      expect(palette['accent'], 0xFF3584E4);
      expect(palette['error'], 0xFFFF938C);
    });

    test('a GNOME accent wins over the theme accent', () {
      final theme = DesktopTheme(colors: adwDark.colors, accent: 'purple');
      expect(theme.palette!['accent'], adwaitaAccentColors['purple']);
    });

    test('needs a background and a text color', () {
      expect(
        const DesktopTheme(colors: {'window_bg_color': 1}).palette,
        isNull,
      );
    });

    test('fills in palette and font when config defines none', () {
      final merged = LoadedSystemTheme.none.withDesktopFallback(adwDark);
      expect(merged.paletteFromDesktop, isTrue);
      expect(merged.isDark, isTrue);
      expect(merged.roles, DesktopTheme.roles);
      expect(merged.font!.family, 'Adwaita Sans');
      expect(merged.font!.monospace, 'Adwaita Mono');
      final scheme = colorSchemeFromPalette(
        merged.palette!,
        brightness: Brightness.dark,
        roles: merged.roles,
      );
      expect(scheme.primary, const Color(0xFF3584E4));
    });

    test('config palette and font fields take precedence', () {
      const config = LoadedSystemTheme(
        palette: ThemePalette({'base': 0xFFFFFFFF, 'text': 0xFF000000}),
        isDark: false,
        roles: {'primary': 'text'},
        font: FontConfig(family: 'JetBrains Mono', fallback: ['Noto Sans']),
      );
      final merged = config.withDesktopFallback(adwDark);
      expect(merged.paletteFromDesktop, isFalse);
      expect(merged.palette, config.palette);
      expect(merged.isDark, isFalse);
      expect(merged.roles, {'primary': 'text'});
      expect(merged.font!.family, 'JetBrains Mono');
      expect(merged.font!.fallback, ['Noto Sans']);
      expect(merged.font!.monospace, 'Adwaita Mono');
    });

    test('without a desktop theme the config is unchanged', () {
      const config = LoadedSystemTheme(errors: ['x']);
      expect(identical(config.withDesktopFallback(null), config), isTrue);
    });
  });
}
