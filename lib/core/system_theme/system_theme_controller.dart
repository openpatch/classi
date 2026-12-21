import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'desktop_theme.dart';
import 'system_theme_loader.dart';

/// Talks to the Linux runner (`linux/runner/desktop_theme_channel.cc`): reads
/// the GTK theme and colors the GTK header bar.
class DesktopThemeChannel {
  const DesktopThemeChannel();

  static const _channel = MethodChannel('org.openpatch.classi/desktop_theme');

  static bool get isSupported => !kIsWeb && Platform.isLinux;

  /// The current GTK theme; null where the runner does not provide one.
  Future<DesktopTheme?> load() async {
    if (!isSupported) return null;
    try {
      final map = await _channel.invokeMapMethod<Object?, Object?>('get');
      return map == null ? null : DesktopTheme.fromMap(map);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Calls [onChanged] whenever the GTK theme, font or accent changes.
  void listen(void Function(DesktopTheme theme) onChanged) {
    if (!isSupported) return;
    _channel.setMethodCallHandler((call) async {
      final arguments = call.arguments;
      if (call.method == 'changed' && arguments is Map) {
        onChanged(DesktopTheme.fromMap(arguments));
      }
    });
  }

  void stopListening() {
    if (isSupported) _channel.setMethodCallHandler(null);
  }

  /// Colors the header bar; null colors restore the GTK theme's.
  Future<void> setHeaderBarColors({int? background, int? foreground}) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('setHeaderBar', {
        'background': background,
        'foreground': foreground,
      });
    } on MissingPluginException {
      // Not running in the Classi runner (tests, child windows).
    }
  }
}

/// Loads the desktop theme config and reloads it whenever `config.json`, the
/// palette file or the symlink pointing at it changes (e.g. a Hyprland theme
/// switcher re-pointing `~/.config/hypr/active-theme.conf`).
///
/// What `config.json` leaves undefined (palette, font) comes from the GTK
/// theme on Linux, which is followed live too.
class SystemThemeController extends ChangeNotifier {
  SystemThemeController({
    SystemThemeLoader? loader,
    bool? enabled,
    this._desktopChannel = const DesktopThemeChannel(),
  }) : _loader = loader ?? SystemThemeLoader(),
       _enabled = enabled ?? isSupportedPlatform;

  static bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isLinux || Platform.isMacOS || Platform.isWindows);

  final SystemThemeLoader _loader;
  final bool _enabled;
  final DesktopThemeChannel _desktopChannel;

  LoadedSystemTheme _config = LoadedSystemTheme.none;
  DesktopTheme? _desktop;
  LoadedSystemTheme _state = LoadedSystemTheme.none;
  final List<StreamSubscription<FileSystemEvent>> _watchers = [];
  final Set<String> _loadedFontFiles = {};
  Timer? _debounce;
  bool _disposed = false;

  LoadedSystemTheme get state => _state;
  String get configPath => _loader.configPath;

  Future<void> initialize() async {
    if (!_enabled) return;
    _desktopChannel.listen(_setDesktop);
    final desktop = await _desktopChannel.load();
    if (_disposed) return;
    _desktop ??= desktop;
    await _reload();
  }

  void _setDesktop(DesktopTheme desktop) {
    if (_disposed || desktop == _desktop) return;
    _desktop = desktop;
    _state = _config.withDesktopFallback(desktop);
    notifyListeners();
  }

  Future<void> _reload() async {
    final LoadedSystemTheme next;
    try {
      next = await _loader.load();
    } catch (error) {
      debugPrint('classi: failed to load system theme: $error');
      return;
    }
    if (_disposed) return;
    for (final error in next.errors) {
      debugPrint('classi theme: $error');
    }
    await _loadFontFiles(next);
    if (_disposed) return;
    _config = next;
    _state = next.withDesktopFallback(_desktop);
    _watch(next.watchedFiles);
    notifyListeners();
  }

  Future<void> _loadFontFiles(LoadedSystemTheme theme) async {
    final files = theme.font?.files ?? const {};
    for (final entry in files.entries) {
      final key = '${entry.key}\u0000${entry.value}';
      if (_loadedFontFiles.contains(key)) continue;
      try {
        final bytes = await File(entry.value).readAsBytes();
        final loader = FontLoader(entry.key)
          ..addFont(Future.value(ByteData.sublistView(bytes)));
        await loader.load();
        _loadedFontFiles.add(key);
      } catch (error) {
        debugPrint(
          'classi theme: font "${entry.key}" (${entry.value}): $error',
        );
      }
    }
  }

  void _watch(Set<String> files) {
    for (final watcher in _watchers) {
      unawaited(watcher.cancel());
    }
    _watchers.clear();

    // Watch directories rather than files: editors and `ln -sf` replace files,
    // and inotify on a symlink follows its target, missing re-pointing.
    final byDirectory = <String, Set<String>>{};
    for (final file in files) {
      var directory = p.dirname(file);
      var name = p.basename(file);
      // Not created yet (e.g. ~/.config/classi): watch for its creation.
      while (!Directory(directory).existsSync()) {
        name = p.basename(directory);
        final parent = p.dirname(directory);
        if (parent == directory) break;
        directory = parent;
      }
      byDirectory.putIfAbsent(directory, () => {}).add(name);
    }

    for (final entry in byDirectory.entries) {
      final directory = Directory(entry.key);
      if (!directory.existsSync()) continue;
      try {
        _watchers.add(
          directory.watch().listen((event) {
            final names = {
              p.basename(event.path),
              if (event is FileSystemMoveEvent && event.destination != null)
                p.basename(event.destination!),
            };
            if (names.any(entry.value.contains)) _scheduleReload();
          }, onError: (Object error) {}),
        );
      } on FileSystemException catch (error) {
        debugPrint('classi theme: cannot watch ${entry.key}: $error');
      }
    }
  }

  void _scheduleReload() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      unawaited(_reload());
    });
  }

  @override
  void dispose() {
    _disposed = true;
    if (_enabled) _desktopChannel.stopListening();
    _debounce?.cancel();
    for (final watcher in _watchers) {
      unawaited(watcher.cancel());
    }
    super.dispose();
  }
}
