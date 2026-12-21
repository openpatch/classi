import 'dart:io';
import 'dart:ui' as ui;

import 'package:classi/features/annotations/annotation_data.dart';
import 'package:classi/features/annotations/annotation_screen.dart';
import 'package:classi/features/annotations/board.dart';
import 'package:classi/features/annotations/ink.dart';
import 'package:classi/features/annotations/ink_layer.dart';
import 'package:classi/shared/widgets/material_compat.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';

import 'support/pdfium.dart';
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
            localizationsDelegates: appLocalizationDelegates(context),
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
    expect(tester.widget<InkLayer>(layer).width, 2);
    for (final preset in [1, 2, 3, 5]) {
      await tester.tap(find.byTooltip("${'ink_width'.tr()} $preset"));
      await tester.pumpAndSettle();
      expect(tester.widget<InkLayer>(layer).width, preset);
    }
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
    await tester.tap(find.byTooltip('ink_select'.tr()));
    await tester.pumpAndSettle();
    final origin = tester.getTopLeft(layer);
    final scale = tester.getSize(layer).width / pageWidth;
    await tester.tapAt(origin + placed.bounds.center * scale);
    await tester.pumpAndSettle();
    // The resize handle sits on the corner of the selection box.
    await tester.dragFrom(
      origin + placed.bounds.bottomRight * scale + const Offset(4, 4),
      const Offset(40, 30),
    );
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

  testWidgets(
    'shortcuts work when an outer widget holds focus and wheel zooms while drawing',
    (tester) async {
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
              localizationsDelegates: appLocalizationDelegates(context),
              // Like the whiteboard window's activity boundary.
              home: Focus(
                autofocus: true,
                child: AnnotationScreen(
                  bytes: bytes!,
                  isPdf: false,
                  onExport: (_) async {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final layer = find.byType(InkLayer);
      await tester.runAsync(
        () => precacheImage(MemoryImage(bytes!), tester.element(layer)),
      );
      await tester.pumpAndSettle();
      final ink = tester.widget<InkLayer>(layer).document;
      await tester.drag(layer, const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(ink.strokes(1), hasLength(1));

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      expect(ink.hasInk, isFalse);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(ink.strokes(1), hasLength(1));

      final controller = tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!;
      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(tester.getCenter(layer)));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -120)));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(controller.value.getMaxScaleOnAxis(), closeTo(1.2, 1e-9));
      final before = controller.value.getTranslation();
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 30)));
      await tester.pump();
      expect(controller.value.getTranslation().y, before.y - 30);
      expect(ink.strokes(1), hasLength(1), reason: 'scrolling does not draw');

      await tester.tap(find.byTooltip('ink_pen_only'.tr()));
      await tester.pumpAndSettle();
      final start = controller.value.getTranslation();
      await tester.timedDrag(
        layer,
        const Offset(-40, -30),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();
      expect(controller.value.getTranslation(), isNot(start));
      expect(ink.strokes(1), hasLength(1), reason: 'fingers pan instead');

      // The palette opens from the color button in the bottom bar.
      final stroke = ink.strokes(1).single;
      await tester.tap(find.byTooltip('ink_select'.tr()));
      await tester.pumpAndSettle();
      final selection = tester.widget<InkLayer>(layer).selection!;
      selection.select(1, [stroke]);
      await tester.pump();
      await tester.tap(find.byTooltip('ink_color'.tr()));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('ink_color_blue'.tr()));
      await tester.pumpAndSettle();
      expect(ink.strokes(1).single.color, const Color(0xff145ac4));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(ink.strokes(1), hasLength(2));
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      expect(ink.strokes(1), hasLength(1));
      ink.undo();
      ink.undo();
      ink.undo();
      expect(ink.strokes(1).single.color, stroke.color);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('page controls insert, move, remove and undo pages in a PDF', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final bytes = await tester.runAsync(() async {
      await initPdfrxForTest(Directory.systemTemp.path);
      final source = pw.Document();
      for (var i = 0; i < 3; i++) {
        source.addPage(
          pw.Page(
            pageFormat: const PdfPageFormat(400, 300),
            margin: pw.EdgeInsets.zero,
            build: (_) => pw.SizedBox(),
          ),
        );
      }
      return source.save();
    });
    final saves = <String>[];
    await tester.pumpWidget(
      EasyLocalization(
        assetLoader: const TestTranslationLoader(),
        supportedLocales: const [Locale('en')],
        path: 'assets/translations',
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: appLocalizationDelegates(context),
            home: AnnotationScreen(
              bytes: bytes!,
              isPdf: true,
              initial: const AnnotationData(pages: {}, boards: []),
              onSave: (json) async => saves.add(json),
              onExport: (_) async {},
            ),
          ),
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> expectPages(String label) async {
      await settle();
      expect(find.text(label), findsOneWidget);
    }

    await expectPages('1 / 3');
    await tester.tap(find.byTooltip('ink_next_page'.tr()));
    await expectPages('2 / 3');

    // Insert a blank page after page 2.
    await tester.tap(find.byTooltip('ink_pages'.tr()));
    await settle();
    await tester.tap(find.text('ink_insert_after'.tr()));
    await settle();
    await tester.tap(find.text('ink_blank'.tr()));
    await expectPages('3 / 4');

    // Move it before page 2, then remove it again.
    await tester.tap(find.byTooltip('ink_pages'.tr()));
    await settle();
    await tester.tap(find.text('ink_page_earlier'.tr()));
    await expectPages('2 / 4');
    await tester.tap(find.byTooltip('ink_pages'.tr()));
    await settle();
    await tester.tap(find.text('ink_remove_page'.tr()));
    await expectPages('2 / 3');

    // Undo brings the board back in its moved place, before the page in
    // view, which stays in view.
    await tester.tap(find.byIcon(Icons.undo));
    await expectPages('3 / 4');
    await tester.tap(find.byIcon(Icons.undo));
    await expectPages('2 / 4');
    await tester.tap(find.byIcon(Icons.undo));
    await expectPages('2 / 3');

    // Removing a source page is saved as an explicit order.
    await tester.tap(find.byTooltip('ink_pages'.tr()));
    await settle();
    await tester.tap(find.text('ink_remove_page'.tr()));
    await expectPages('2 / 2');
    // Saved copies autosave.
    await settle();
    final saved = await tester.runAsync(
      () => AnnotationData.decode(saves.last),
    );
    expect(saved!.order, [1, 3]);
    expect(saved.boards, [BoardTemplate.blank]);
    await tester.pumpWidget(const SizedBox());
    await settle();
  });
}
