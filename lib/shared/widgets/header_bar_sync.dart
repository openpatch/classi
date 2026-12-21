import 'package:material_ui/material_ui.dart';

import '../../core/system_theme/system_theme_controller.dart';

/// Colors the native GTK header bar like the app's surface, so the window
/// frame matches a custom or built-in palette. When the app uses the GTK
/// theme's own colors the header bar keeps the theme's styling.
class HeaderBarSync extends StatefulWidget {
  const HeaderBarSync({
    super.key,
    required this.followsDesktop,
    required this.child,
    this.channel = const DesktopThemeChannel(),
  });

  final bool followsDesktop;
  final Widget child;
  final DesktopThemeChannel channel;

  @override
  State<HeaderBarSync> createState() => _HeaderBarSyncState();
}

class _HeaderBarSyncState extends State<HeaderBarSync> {
  (int?, int?)? _sent;

  @override
  Widget build(BuildContext context) {
    if (DesktopThemeChannel.isSupported) {
      final scheme = Theme.of(context).colorScheme;
      final colors = widget.followsDesktop
          ? (null, null)
          : (scheme.surface.toARGB32(), scheme.onSurface.toARGB32());
      if (colors != _sent) {
        _sent = colors;
        widget.channel.setHeaderBarColors(
          background: colors.$1,
          foreground: colors.$2,
        );
      }
    }
    return widget.child;
  }
}
