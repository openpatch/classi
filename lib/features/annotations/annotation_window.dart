import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../../shared/theme/window_theme.dart';
import '../../shared/widgets/material_compat.dart';
import '../../shared/widgets/security_activity_boundary.dart';
import '../../shared/windows/desktop_window.dart';
import 'annotation_screen.dart';
import 'annotation_writer.dart';

final annotationWindowProvider = Provider((ref) {
  final window = AnnotationWindow();
  ref.onDispose(window.dispose);
  return window;
});

/// Only the main process owns the attachment writer and the file picker.
class AnnotationWindow extends ChangeNotifier {
  AnnotationWindow({DesktopWindow? window})
    : _window = window ?? DesktopWindow();

  final DesktopWindow _window;
  bool _opening = false;
  bool active = false;
  bool blank = false;
  int _generation = 0;

  Future<bool> open({
    required Uint8List bytes,
    required bool isPdf,
    required String language,
    required ThemeMode themeMode,
    required Map<String, dynamic> state,
    required void Function(Map<String, dynamic>) bringBack,
    required Future<void> Function(String)? save,
    required Future<void> Function(Uint8List) export,
    required VoidCallback activity,
    Future<Uint8List?> Function()? pickImage,
  }) async {
    if (active || _opening) return false;
    _opening = true;
    final generation = ++_generation;
    final output = BytesBuilder(copy: false);
    final opened = await _window.open(
      'annotation',
      {
        'language': language,
        'themeMode': themeMode.name,
        'isPdf': isPdf,
        'canSave': save != null,
        'state': state,
      },
      source: bytes,
      onMessage: (message) async {
        if (generation != _generation) return;
        final action = message['action'];
        if (action == 'activity') {
          activity();
          return;
        }
        if (action == 'return') {
          final drawing = message['state'] as Map<String, dynamic>;
          close();
          bringBack(drawing);
          return;
        }
        if (action == 'chunk') {
          output.add(base64Decode(message['data'] as String));
          return;
        }
        String result = 'ok';
        try {
          if (action == 'pick') {
            final bytes = await pickImage!();
            if (generation != _generation) return;
            if (bytes != null) {
              const chunk = 48 * 1024;
              for (var start = 0; start < bytes.length; start += chunk) {
                final end = (start + chunk).clamp(0, bytes.length);
                _window.send({
                  'imageChunk': base64Encode(
                    Uint8List.sublistView(bytes, start, end),
                  ),
                });
              }
            }
          } else if (action == 'save') {
            await save!(message['data'] as String);
          } else if (action == 'export') {
            await export(output.takeBytes());
          } else {
            return;
          }
        } on AnnotationConflict {
          result = 'conflict';
        } catch (_) {
          result = 'failed';
        }
        if (generation == _generation) {
          _window.send({'id': message['id'], 'result': result});
        }
      },
      onExit: () {
        if (generation == _generation && active) close();
      },
    );
    if (generation != _generation) return false;
    _opening = false;
    active = opened;
    notifyListeners();
    return opened;
  }

  void toggleBlank() {
    blank = !blank;
    _window.send({'blank': blank});
    notifyListeners();
  }

  void bringBack() => _window.send({'return': true});

  void close() {
    _generation++;
    _opening = active = blank = false;
    _window.close();
    notifyListeners();
  }

  @override
  void dispose() {
    _generation++;
    _window.close();
    super.dispose();
  }
}

/// Keep controls available while the teacher navigates in the main window.
class BoardControls extends ConsumerWidget {
  const BoardControls({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final window = ref.watch(annotationWindowProvider);
    return ListenableBuilder(
      listenable: window,
      child: child,
      builder: (context, child) => Stack(
        fit: StackFit.expand,
        children: [
          child!,
          if (window.active)
            Positioned(
              left: 12,
              bottom: 12,
              right: 12,
              child: SafeArea(
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Material(
                    elevation: 5,
                    borderRadius: BorderRadius.circular(24),
                    child: Wrap(
                      children: [
                        TextButton.icon(
                          label: Text(
                            (window.blank ? 'ink_resume' : 'ink_blank_board')
                                .tr(),
                          ),
                          icon: Icon(
                            window.blank
                                ? Icons.visibility
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: window.toggleBlank,
                        ),
                        TextButton.icon(
                          label: Text('ink_return'.tr()),
                          icon: const Icon(Icons.move_to_inbox_outlined),
                          onPressed: window.bringBack,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Commands from the main window and acknowledgements for saves/exports.
class _ChildBridge with WindowListener {
  final blank = ValueNotifier(false);
  final returnRequest = ValueNotifier(0);
  final _requests = <int, Completer<void>>{};
  int _nextId = 0;

  final _picked = BytesBuilder(copy: false);
  Future<Uint8List?> pickImage() async {
    _picked.clear();
    await request('pick');
    return _picked.isEmpty ? null : _picked.takeBytes();
  }

  void receive(Map<String, dynamic> message) {
    if (message['imageChunk'] case final String chunk) {
      _picked.add(base64Decode(chunk));
      return;
    }
    if (message['blank'] case final bool value) blank.value = value;
    if (message['return'] == true) onWindowClose();
    final pending = _requests.remove(message['id']);
    if (pending == null) return;
    switch (message['result']) {
      case 'ok':
        pending.complete();
      case 'conflict':
        pending.completeError(const AnnotationConflict());
      default:
        pending.completeError(StateError('Window request failed'));
    }
  }

  @override
  void onWindowClose() => returnRequest.value++;

  Future<void> request(String action, [String? data]) {
    final id = ++_nextId;
    final pending = _requests[id] = Completer<void>();
    DesktopWindow.reply({'id': id, 'action': action, 'data': data});
    return pending.future;
  }

  Future<void> export(Uint8List bytes) async {
    const chunk = 48 * 1024;
    for (var start = 0; start < bytes.length; start += chunk) {
      final end = (start + chunk).clamp(0, bytes.length);
      DesktopWindow.reply({
        'action': 'chunk',
        'data': base64Encode(Uint8List.sublistView(bytes, start, end)),
      });
    }
    await request('export');
  }
}

Future<void> runAnnotationWindow() async {
  final bridge = _ChildBridge();
  final data = await DesktopWindow.receive(onMessage: bridge.receive);
  await EasyLocalization.ensureInitialized();
  await windowManager.setTitle('Classi · Whiteboard');
  windowManager.addListener(bridge);
  await windowManager.setPreventClose(true);
  final state = data['state'] as Map<String, dynamic>;
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('de')],
      startLocale: Locale(data['language'] as String),
      saveLocale: false,
      fallbackLocale: const Locale('en'),
      path: 'assets/translations',
      child: SeparateWindowTheme(
        mode: data['themeMode'],
        builder: (context, theme, frame) => MaterialApp(
          title: 'Classi · Whiteboard',
          debugShowCheckedModeBanner: false,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: appLocalizationDelegates(context),
          theme: theme.light,
          darkTheme: theme.dark,
          themeMode: theme.mode,
          builder: (context, child) => legacyMaterialBridge(
            frame(
              ValueListenableBuilder(
                valueListenable: bridge.blank,
                child: child,
                builder: (_, blank, child) => Stack(
                  fit: StackFit.expand,
                  children: [
                    ExcludeFocus(excluding: blank, child: child!),
                    if (blank)
                      const ModalBarrier(
                        color: Colors.black,
                        dismissible: false,
                      ),
                  ],
                ),
              ),
            ),
          ),
          home: SecurityActivityBoundary(
            onActivity: () => DesktopWindow.reply({'action': 'activity'}),
            child: AnnotationScreen(
              bytes: data['source'] as Uint8List,
              isPdf: data['isPdf'] as bool,
              transfer: state,
              returnRequest: bridge.returnRequest,
              onSave: data['canSave'] == true
                  ? (json) => bridge.request('save', json)
                  : null,
              onPickImage: bridge.pickImage,
              onExport: bridge.export,
              onMove: (state) async {
                DesktopWindow.reply({'action': 'return', 'state': state});
                return true;
              },
            ),
          ),
        ),
      ),
    ),
  );
  await WidgetsBinding.instance.endOfFrame;
  await windowManager.show();
  DesktopWindow.reportReady();
}
