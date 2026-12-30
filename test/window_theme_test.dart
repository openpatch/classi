import 'package:classi/core/system_theme/system_theme_controller.dart';
import 'package:classi/core/system_theme/system_theme_loader.dart';
import 'package:classi/core/system_theme/theme_palette.dart';
import 'package:classi/shared/theme/window_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Theme extends SystemThemeController {
  _Theme(this.value) : super(enabled: false);
  final LoadedSystemTheme value;
  @override
  LoadedSystemTheme get state => value;
}

LoadedSystemTheme _dark({required bool fromDesktop}) => LoadedSystemTheme(
  palette: const ThemePalette({'base': 0xff1e1e2e, 'text': 0xffcdd6f4}),
  isDark: true,
  paletteFromDesktop: fromDesktop,
);

void main() {
  test('a mode chosen against the desktop drops the desktop colors', () {
    final dark = WindowTheme(_dark(fromDesktop: true), ThemeMode.system);
    expect(dark.mode, ThemeMode.dark);
    expect(dark.followsDesktop, isTrue);
    final light = WindowTheme(_dark(fromDesktop: true), ThemeMode.light);
    expect(light.mode, ThemeMode.light);
    expect(light.followsDesktop, isFalse);
  });

  testWidgets('a separate window colors its title bar like the main one', (
    tester,
  ) async {
    final sent = <Map<Object?, Object?>>[];
    tester.binding.defaultBinaryMessenger.allMessagesHandler =
        (channel, handler, message) async {
          if (message != null && channel.contains('desktop_theme')) {
            final call = const StandardMethodCodec().decodeMethodCall(message);
            if (call.method == 'setHeaderBar') {
              sent.add(call.arguments as Map<Object?, Object?>);
            }
            return const StandardMethodCodec().encodeSuccessEnvelope(null);
          }
          return handler?.call(message);
        };
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.allMessagesHandler = null,
    );
    final controller = _Theme(_dark(fromDesktop: false));
    addTearDown(controller.dispose);
    late ColorScheme scheme;
    await tester.pumpWidget(
      SeparateWindowTheme(
        mode: 'light',
        controller: controller,
        builder: (_, theme, frame) => MaterialApp(
          theme: theme.light,
          darkTheme: theme.dark,
          themeMode: theme.mode,
          builder: (_, child) => frame(child!),
          home: Builder(
            builder: (context) {
              scheme = Theme.of(context).colorScheme;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(scheme.brightness, Brightness.dark);
    expect(sent.last['background'], scheme.surface.toARGB32());
    expect(sent.last['foreground'], scheme.onSurface.toARGB32());
  }, skip: !DesktopThemeChannel.isSupported);
}
