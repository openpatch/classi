import 'dart:ui' as ui;

import 'package:classi/features/annotations/annotation_data.dart';
import 'package:classi/features/annotations/annotation_screen.dart';
import 'package:classi/features/annotations/ink.dart';
import 'package:classi/features/annotations/ink_layer.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_translation_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('draw, navigate, undo and confirm before leaving an image', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(350, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final bytes = await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder).drawColor(Colors.white, ui.BlendMode.src);
      final image = await recorder.endRecording().toImage(240, 160);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return png!.buffer.asUint8List();
    });
    await tester.pumpWidget(
      EasyLocalization(
        assetLoader: const TestTranslationLoader(),
        supportedLocales: const [Locale('en')],
        path: 'assets/translations',
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: const Scaffold(body: Text('Original')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Original'));
    await tester.runAsync(() => precacheImage(MemoryImage(bytes!), context));
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AnnotationScreen(
          bytes: bytes!,
          isPdf: false,
          onExport: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final layer = find.byType(InkLayer);
    expect(tester.getSize(layer), const Size(240, 160));
    final ink = tester.widget<InkLayer>(layer).document;
    await tester.drag(layer, const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(ink.strokes(1), hasLength(1));
    await tester.tap(find.byTooltip('ink_navigate'.tr()));
    await tester.pumpAndSettle();
    await tester.dragFrom(tester.getCenter(layer), const Offset(30, 20));
    await tester.pumpAndSettle();
    expect(ink.strokes(1), hasLength(1));
    await tester.tap(find.byIcon(Icons.undo));
    await tester.pumpAndSettle();
    expect(ink.hasInk, isFalse);
    await tester.tap(find.byIcon(Icons.redo));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('ink_discard_title'.tr()), findsOneWidget);
    await tester.tap(find.text('cancel'.tr()));
    await tester.pumpAndSettle();
    expect(ink.hasInk, isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('ink_discard'.tr()));
    await tester.pumpAndSettle();
    expect(find.text('Original'), findsOneWidget);
    final saves = <String>[];
    void open([AnnotationData? initial]) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AnnotationScreen(
            bytes: bytes!,
            isPdf: false,
            initial: initial,
            onSave: (json) async => saves.add(json),
            onExport: (_) async {},
          ),
        ),
      );
    }

    open();
    await tester.pumpAndSettle();
    await tester.tap(layer);
    await tester.pump(const Duration(seconds: 1));
    expect(saves, isEmpty);
    await tester.tap(find.byTooltip('ink_save_copy'.tr()));
    await tester.pumpAndSettle();
    expect(saves, hasLength(1));
    await tester.tap(layer);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(saves, hasLength(2));
    await tester.tap(layer);
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(saves, hasLength(3));
    expect(find.text('Original'), findsOneWidget);
    final restored = await tester.runAsync(
      () => AnnotationData.decode(saves.last),
    );
    open(restored);
    await tester.pumpAndSettle();
    expect(tester.widget<InkLayer>(layer).document.strokes(1), hasLength(3));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(saves, hasLength(3));

    final placed = PlacedImage(bytes!, const Rect.fromLTWH(200, 100, 500, 350));
    open(
      AnnotationData(
        pages: {
          1: [placed],
        },
        boards: [],
      ),
    );
    await tester.pumpAndSettle();
    final doc = tester.widget<InkLayer>(layer).document;
    await tester.tap(find.byIcon(Icons.photo_size_select_large));
    await tester.pumpAndSettle();
    await tester.drag(find.byIcon(Icons.open_in_full), const Offset(40, 30));
    await tester.pumpAndSettle();
    final enlarged = doc.images(1).single.bounds;
    expect(enlarged.width, greaterThan(placed.bounds.width));
    expect(enlarged.width / enlarged.height, closeTo(500 / 350, .001));
    await tester.drag(layer, const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(doc.images(1).single.bounds.left, greaterThan(enlarged.left));
    doc.undo();
    expect(doc.images(1).single.bounds, enlarged);
    doc.undo();
    expect(doc.images(1).single, placed);
    await tester.pumpWidget(const SizedBox());
  });
}
