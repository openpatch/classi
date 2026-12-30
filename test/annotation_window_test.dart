import 'dart:convert';
import 'dart:typed_data';

import 'package:classi/features/annotations/annotation_window.dart';
import 'package:classi/features/annotations/annotation_writer.dart';
import 'package:classi/features/annotations/ink.dart';
import 'package:classi/shared/widgets/material_compat.dart';
import 'package:classi/shared/windows/desktop_window.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_translation_loader.dart';

import 'package:flutter_test/flutter_test.dart';

class _Runner implements DesktopWindow {
  final sent = <Map<String, Object?>>[];
  late void Function(Map<String, dynamic>) receive;
  bool closed = false;

  @override
  Future<bool> open(
    String role,
    Map<String, Object?> payload, {
    Uint8List? source,
    void Function(Map<String, dynamic>)? onMessage,
    void Function()? onExit,
  }) async {
    expect(role, 'annotation');
    expect(payload.containsKey('fileKey'), isFalse);
    expect(payload['themeMode'], 'dark');
    expect(source, [1, 2, 3]);
    receive = onMessage!;
    return true;
  }

  @override
  void send(Map<String, Object?> message) => sent.add(message);
  @override
  void close() => closed = true;
}

void main() {
  testWidgets(
    'main window stays interactive while board controls are visible',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      final runner = _Runner();
      final window = AnnotationWindow(window: runner);
      addTearDown(window.dispose);
      var tapped = false;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [annotationWindowProvider.overrideWithValue(window)],
          child: EasyLocalization(
            assetLoader: const TestTranslationLoader(),
            supportedLocales: const [Locale('en')],
            path: 'assets/translations',
            child: Builder(
              builder: (context) => MaterialApp(
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: appLocalizationDelegates(context),
                builder: (_, child) => BoardControls(child: child!),
                home: Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () => tapped = true,
                      child: const Text('Lesson'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await window.open(
        bytes: Uint8List.fromList([1, 2, 3]),
        isPdf: true,
        language: 'en',
        themeMode: ThemeMode.dark,
        state: {},
        bringBack: (_) {},
        save: null,
        export: (_) async {},
        activity: () {},
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Lesson'));
      expect(tapped, isTrue);
      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pumpAndSettle();
      expect(window.blank, isTrue);
      await tester.tap(find.byIcon(Icons.move_to_inbox_outlined));
      expect(runner.sent.last, {'return': true});
      window.close();
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.move_to_inbox_outlined), findsNothing);
    },
  );

  test(
    'window handoff preserves history across pages, including erased strokes',
    () {
      final ink = InkDocument();
      for (final page in [1, 2]) {
        ink.begin(page, Offset.zero, InkTool.pen, Colors.blue, 4);
        ink.move(const Offset(20, 40));
        ink.finish();
      }
      ink.begin(
        1,
        Offset.zero,
        InkTool.eraser,
        Colors.black,
        2,
        eraserMode: EraserMode.stroke,
      );
      ink.finish();
      ink.undo();
      final json =
          jsonDecode(jsonEncode(ink.windowState())) as Map<String, dynamic>;
      expect(json['strokes'], hasLength(2));
      final restored = InkDocument.fromWindow(json);
      expect(restored.strokes(1).single.points.last, const Offset(20, 40));
      restored.redo();
      expect(restored.strokes(1), isEmpty);
      restored.undo();
      restored.undo();
      expect(restored.strokes(1), hasLength(1));
      expect(restored.strokes(2), isEmpty);
    },
  );

  test(
    'parent owns save, export, blanking and returning the drawing',
    () async {
      final runner = _Runner();
      final window = AnnotationWindow(window: runner);
      addTearDown(window.dispose);
      final saves = <String>[];
      final exports = <Uint8List>[];
      final returns = <Map<String, dynamic>>[];
      var activity = 0;
      Future<bool> open() => window.open(
        bytes: Uint8List.fromList([1, 2, 3]),
        isPdf: true,
        language: 'de',
        themeMode: ThemeMode.dark,
        state: {},
        bringBack: returns.add,
        activity: () => activity++,
        save: (json) async {
          if (json == 'stale') throw const AnnotationConflict();
          saves.add(json);
        },
        export: (bytes) async => exports.add(bytes),
        pickImage: () async => Uint8List(50000),
      );
      expect(await open(), isTrue);
      expect(await open(), isFalse);
      window.toggleBlank();
      expect(runner.sent.last['blank'], true);
      window.toggleBlank();
      expect(runner.sent.last['blank'], false);
      runner.receive({'action': 'activity'});
      expect(activity, 1);
      runner.receive({'action': 'save', 'id': 1, 'data': 'stroke'});
      await pumpEventQueue();
      expect(runner.sent.last, {'id': 1, 'result': 'ok'});
      expect(saves, ['stroke']);
      runner.receive({'action': 'save', 'id': 2, 'data': 'stale'});
      await pumpEventQueue();
      expect(runner.sent.last, {'id': 2, 'result': 'conflict'});
      for (final chunk in [
        [5, 6],
        [7],
      ]) {
        runner.receive({'action': 'chunk', 'data': base64Encode(chunk)});
      }
      runner.receive({'action': 'export', 'id': 3});
      await pumpEventQueue();
      expect(exports.single, [5, 6, 7]);
      runner.receive({'action': 'pick', 'id': 5});
      await pumpEventQueue();
      expect(runner.sent.last, {'id': 5, 'result': 'ok'});
      expect(
        runner.sent
            .where((m) => m.containsKey('imageChunk'))
            .expand((m) => base64Decode(m['imageChunk'] as String)),
        hasLength(50000),
      );
      window.bringBack();
      expect(runner.sent.last, {'return': true});
      runner.receive({
        'action': 'return',
        'state': {'pen': 12},
      });
      expect(returns.single['pen'], 12);
      expect(window.active, false);
      expect(runner.closed, true);
      expect(await open(), isTrue);
      window.close();
      runner.receive({'action': 'save', 'id': 4, 'data': 'after lock'});
      runner.receive({
        'action': 'return',
        'state': {'pen': 22},
      });
      expect(saves, ['stroke']);
      expect(returns, hasLength(1));
    },
  );
}
