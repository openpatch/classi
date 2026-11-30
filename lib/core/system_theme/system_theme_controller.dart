import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'system_theme_loader.dart';

/// Loads the desktop theme config and reloads it whenever `config.json`, the
/// palette file or the symlink pointing at it changes (e.g. a Hyprland theme
/// switcher re-pointing `~/.config/hypr/active-theme.conf`).
class SystemThemeController extends ChangeNotifier {
  SystemThemeController({SystemThemeLoader? loader, bool? enabled})
    : _loader = loader ?? SystemThemeLoader(),
      _enabled = enabled ?? isSupportedPlatform;

  static bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isLinux || Platform.isMacOS || Platform.isWindows);

  final SystemThemeLoader _loader;
  final bool _enabled;

  LoadedSystemTheme _state = LoadedSystemTheme.none;
  final List<StreamSubscription<FileSystemEvent>> _watchers = [];
  final Set<String> _loadedFontFiles = {};
  Timer? _debounce;
  bool _disposed = false;

  LoadedSystemTheme get state => _state;
  String get configPath => _loader.configPath;

  Future<void> initialize() async {
    if (!_enabled) return;
    await _reload();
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
    _state = next;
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
    _debounce?.cancel();
    for (final watcher in _watchers) {
      unawaited(watcher.cancel());
    }
    super.dispose();
  }
}
