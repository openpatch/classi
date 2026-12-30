import 'dart:math' as math;
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:classi/features/annotations/annotation_data.dart';
import 'package:classi/features/annotations/board.dart';
import 'package:classi/features/annotations/image_input.dart';
import 'package:classi/features/annotations/ink.dart';
import 'package:classi/features/annotations/ink_export.dart';
import 'package:classi/features/annotations/ink_layer.dart';
import 'package:classi/features/annotations/laser_trail.dart';
import 'package:classi/features/annotations/ink_shapes.dart';
import 'package:classi/features/annotations/selection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import 'support/pdfium.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'pen starts thin over the same distance at different sample rates',
    () async {
      final ink = InkDocument();
      for (final y in [20.0, 60.0, 100.0]) {
        ink.begin(
          1,
          Offset(20, y),
          InkTool.pen,
          Colors.black,
          20,
          pressure: y == 100 ? 1 : null,
        );
        if (y == 60) {
          for (var x = 22.0; x < 120; x += 2) {
            ink.move(Offset(x, y));
          }
        }
        ink.move(Offset(120, y));
        ink.finish();
      }
      ink
        ..begin(1, const Offset(20, 140), InkTool.pen, Colors.black, 20)
        ..finish();
      final saved = AnnotationData.fromJson(
        jsonDecode(
          await AnnotationData(pages: ink.snapshot(), boards: []).encode(),
        ),
      );
      final legacy = InkStroke.fromJson(
        {
          ...ink.strokes(1).first.toJson(),
          'points': [
            [20, 180],
            [120, 180],
          ],
        }..remove('taper'),
      );
      final recorder = ui.PictureRecorder();
      paintInk(ui.Canvas(recorder), const Size(1000, 200), [
        ...saved.pages[1]!.whereType<InkStroke>(),
        legacy,
      ]);
      final picture = recorder.endRecording();
      final image = await picture.toImage(1000, 200);
      final data = await image.toByteData();
      image.dispose();
      picture.dispose();
      int alpha(int x, int y) => data!.getUint8(4 * (y * 1000 + x) + 3);
      for (final y in [20, 60, 100]) {
        expect(alpha(20, y + 3), 255);
        expect(alpha(20, y + 7), 0);
        expect(alpha(40, y + 6), 255);
        expect(alpha(40, y + 9), 0);
        expect(alpha(65, y + 8), 255);
      }
      expect(alpha(20, 148), 255);
      expect(alpha(20, 188), 255);
    },
  );

  testWidgets('pen replaces the mouse cursor with a moving ink dot', (
    tester,
  ) async {
    final doc = InkDocument();
    Future<void> show(Color color) => tester.pumpWidget(
      InkLayer(
        document: doc,
        page: 1,
        tool: InkTool.pen,
        color: color,
        width: 2,
      ),
    );
    await show(Colors.red);
    final layer = find.byType(InkLayer);
    final region = find.descendant(
      of: layer,
      matching: find.byType(MouseRegion),
    );
    expect(tester.widget<MouseRegion>(region).cursor, SystemMouseCursors.none);
    final mouse = await tester.createGesture(kind: ui.PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(10, 10));
    const start = Offset(60, 70);
    const end = Offset(100, 120);
    await mouse.moveTo(start);
    await tester.pump();
    expect(layer, paints..circle(x: 60, y: 70, radius: 3, color: Colors.red));
    await show(Colors.blue);
    expect(layer, paints..circle(x: 60, y: 70, radius: 3, color: Colors.blue));
    await mouse.down(start);
    await mouse.moveTo(end);
    await tester.pump();
    expect(
      layer,
      paints..circle(x: 100, y: 120, radius: 3, color: Colors.blue),
    );
    await mouse.up();
    await mouse.removePointer();
    await tester.pump();
    expect(layer, isNot(paints..circle(radius: 3, color: Colors.blue)));
  });

  testWidgets(
    'pen pressure survives saving, touch is ignored and inverted pen erases',
    (tester) async {
      final ink = InkDocument();
      await tester.pumpWidget(
        InkLayer(
          document: ink,
          page: 1,
          tool: InkTool.pen,
          color: Colors.black,
          width: 4,
          penOnly: true,
          eraserMode: EraserMode.stroke,
        ),
      );
      await tester.tapAt(const Offset(20, 20));
      expect(ink.hasInk, isFalse);
      const kind = ui.PointerDeviceKind.stylus;
      await tester.sendEventToBinding(
        const PointerDownEvent(
          pointer: 30,
          kind: kind,
          position: Offset(10, 10),
          pressureMin: 0,
          pressure: .1,
        ),
      );
      await tester.sendEventToBinding(
        const PointerMoveEvent(
          pointer: 30,
          kind: kind,
          position: Offset(25, 20),
          pressureMin: 0,
          pressure: .9,
        ),
      );
      await tester.pump();
      expect(ink.committed(1), isEmpty);
      await tester.sendEventToBinding(
        const PointerUpEvent(pointer: 30, kind: kind, position: Offset(35, 20)),
      );
      await tester.pump();
      final data = AnnotationData(pages: ink.snapshot(), boards: []);
      final restored = InkDocument(
        AnnotationData.fromJson(jsonDecode(await data.encode())).pages,
      );
      final stroke = restored.strokes(1).single;
      expect(stroke.smooth, isTrue);
      expect(stroke.pressures, hasLength(3));
      expect(stroke.pressures!.first, .1);
      expect(stroke.pressures!.last, inExclusiveRange(.1, .9));
      expect(stroke.points.last, const Offset(43.75, 25));
      final eraser = await tester.startGesture(
        const Offset(10, 10),
        kind: ui.PointerDeviceKind.invertedStylus,
      );
      await eraser.up();
      expect(ink.hasInk, isFalse);
      ink.undo();
      expect(ink.hasInk, isTrue);
    },
  );

  test(
    'image edits share bytes through window transfer and export underneath ink',
    () async {
      Future<Uint8List> png(Color color) async {
        final recorder = ui.PictureRecorder();
        ui.Canvas(recorder).drawColor(color, ui.BlendMode.src);
        final picture = recorder.endRecording();
        final image = await picture.toImage(100, 100);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        picture.dispose();
        return Uint8List.sublistView(data!);
      }

      final photo = await prepareImage(await png(Colors.black));
      final first = PlacedImage(photo.png, const Rect.fromLTWH(0, 0, 500, 500));
      final second = PlacedImage(
        photo.png,
        const Rect.fromLTWH(250, 250, 500, 500),
      );
      final doc = InkDocument()
        ..editImage(1, next: first)
        ..editImage(1, previous: first, next: second);
      final state =
          jsonDecode(jsonEncode(doc.windowState())) as Map<String, dynamic>;
      expect(state['images'], hasLength(1));
      final resume = InkDocument.fromWindow(state)..undo();
      expect(resume.images(1).single.bounds, first.bounds);
      resume.redo();
      expect(resume.images(1).single.bounds, second.bounds);
      resume
        ..begin(
          1,
          const Offset(400, 500),
          InkTool.pen,
          Colors.white,
          80,
          pressure: .1,
        )
        ..move(const Offset(500, 500), pressure: 1)
        ..move(const Offset(600, 500), pressure: 1)
        ..finish();
      final saved = await AnnotationData.decode(
        await AnnotationData(pages: resume.snapshot(), boards: []).encode(),
      );
      final output = await exportSavedAnnotations(
        await png(Colors.white),
        saved,
        isPdf: false,
        cancelled: () => false,
      );
      final codec = await ui.instantiateImageCodec(output);
      final image = (await codec.getNextFrame()).image;
      final pixels = await image.toByteData();
      int red(int x, int y) => pixels!.getUint8(4 * (y * 100 + x));
      expect(red(10, 10), 255);
      expect(red(30, 30), 0);
      expect(red(50, 50), 255);
      expect(red(40, 52), lessThan(100));
      expect(red(60, 52), greaterThan(200));
      image.dispose();
      codec.dispose();
      resume.editImage(1, previous: resume.images(1).single);
      expect(resume.images(1), isEmpty);
      resume.undo();
      expect(resume.images(1), hasLength(1));
    },
  );

  test('history is shared across pages, cancelled strokes preserve redo', () {
    final ink = InkDocument();
    for (final page in [1, 2]) {
      ink.begin(page, Offset.zero, InkTool.pen, Colors.red, 4);
      ink.finish();
    }
    ink.undo();
    expect(ink.strokes(1), hasLength(1));
    expect(ink.strokes(2), isEmpty);
    ink.begin(1, Offset.zero, InkTool.eraser, Colors.red, 4);
    ink.finish(cancel: true);
    expect(ink.strokes(1), hasLength(1));
    ink.redo();
    expect(ink.strokes(2), hasLength(1));
    ink.undo();
    ink.begin(1, Offset.zero, InkTool.highlighter, Colors.yellow, 4);
    ink.finish();
    expect(ink.canRedo, isFalse);
    expect(ink.strokes(1).last.color.a, lessThan(1));
  });

  test('fast stroke-eraser sweep removes crossed strokes in one undo step', () {
    final ink = InkDocument();
    for (final x in [80.0, 140.0, 300.0]) {
      ink.begin(1, Offset(x, 0), InkTool.pen, Colors.red, 4);
      ink.move(Offset(x, 200));
      ink.finish();
    }
    ink.begin(
      1,
      const Offset(0, 100),
      InkTool.eraser,
      Colors.red,
      4,
      eraserMode: EraserMode.stroke,
    );
    ink.move(const Offset(200, 100));
    ink.finish();
    expect(ink.strokes(1).single.points.first.dx, 300);
    ink.undo();
    expect(ink.strokes(1), hasLength(3));
  });

  test('eraser cuts strokes apart and keeps untouched strokes', () {
    final ink = InkDocument();
    ink.begin(1, const Offset(0, 100), InkTool.pen, Colors.red, 4, pressure: 0);
    ink.move(const Offset(100, 100), pressure: 1);
    ink.move(const Offset(200, 100), pressure: 1);
    ink.finish();
    ink.begin(1, const Offset(500, 0), InkTool.highlighter, Colors.red, 4);
    ink.move(const Offset(500, 50));
    ink.finish();
    final untouched = ink.strokes(1).last;
    final radius = eraserRadius(4);
    ink.begin(1, const Offset(100, 50), InkTool.eraser, Colors.red, 4);
    ink.move(const Offset(100, 150));
    ink.finish();
    final strokes = ink.strokes(1).toList();
    expect(strokes, hasLength(3));
    final [left, right, kept] = strokes;
    expect(kept, same(untouched));
    // Cut ends stay tangent to the eraser path, including the pen radius.
    expect(left.points.first, const Offset(0, 100));
    expect(left.points.last.dx, closeTo(100 - radius - 2, .5));
    expect(right.points.first.dx, closeTo(100 + radius + 2, .5));
    expect(right.points.last, const Offset(200, 100));
    expect(left.taper, isTrue);
    expect(right.taper, isFalse);
    expect(left.pressures, hasLength(left.points.length));
    expect(right.pressures, hasLength(right.points.length));
    // Saved pieces load like any other stroke.
    expect(InkStroke.fromJson(right.toJson()).points, right.points);
    ink.undo();
    expect(ink.strokes(1), hasLength(2));
    ink.begin(1, const Offset(900, 900), InkTool.eraser, Colors.red, 4);
    ink.finish();
    expect(ink.canRedo, isTrue, reason: 'erasing nothing is not an edit');
  });

  test(
    'inserted pages keep their position through saving and export',
    () async {
      final order = AnnotationData(
        pages: const {},
        boards: const [BoardTemplate.blank],
        order: AnnotationData.normalizeOrder([1, 3, 2], 3),
      );
      final json = order.toJson();
      expect(json['version'], 2);
      expect(AnnotationData.fromJson(json).order, [1, 3, 2]);
      expect(AnnotationData.normalizeOrder([1, 2, 3], 3), isNull);
      // Removed pages keep an explicit order, even in numbering order.
      expect(AnnotationData.normalizeOrder([1, 2], 3), [1, 2]);
      expect(
        AnnotationData.fromJson({
          ...json,
          'order': [3],
        }).order,
        [3],
      );
      expect(
        AnnotationData(pages: const {}, boards: const []).toJson()['version'],
        1,
      );
      for (final invalid in [
        [1, 1, 2],
        [0, 1],
        <int>[],
      ]) {
        expect(
          () => AnnotationData.fromJson({...json, 'order': invalid}),
          throwsFormatException,
        );
      }

      await initPdfrxForTest(Directory.systemTemp.path);
      final source = pw.Document();
      for (var i = 0; i < 2; i++) {
        source.addPage(
          pw.Page(
            pageFormat: const PdfPageFormat(100, 150),
            margin: pw.EdgeInsets.zero,
            build: (_) => pw.SizedBox(),
          ),
        );
      }
      final ink = InkDocument()
        ..begin(3, const Offset(500, 250), InkTool.pen, Colors.black, 40)
        ..finish();
      final bytes = await exportSavedAnnotations(
        await source.save(),
        AnnotationData(
          pages: ink.snapshot(),
          boards: const [BoardTemplate.blank],
          order: const [1, 3, 2],
        ),
        isPdf: true,
        cancelled: () => false,
      );
      ink.dispose();
      final output = await PdfDocument.openData(bytes);
      addTearDown(output.dispose);
      expect(output.pages.map((p) => p.width), [100, 800, 100]);
      final board = (await output.pages[1].render())!;
      expect(board.pixels[4 * (200 * 800 + 400)], 0);
      board.dispose();
    },
  );

  testWidgets(
    'ink coordinates survive zoom and navigation mode ignores input',
    (tester) async {
      final ink = InkDocument();
      Future<void> draw(double zoom, InkTool tool) async {
        await tester.pumpWidget(
          Center(
            child: Transform.scale(
              scale: zoom,
              child: SizedBox(
                width: 200,
                height: 250,
                child: InkLayer(
                  document: ink,
                  page: 2,
                  tool: tool,
                  color: Colors.red,
                  width: 4,
                ),
              ),
            ),
          ),
        );
        await tester.tapAt(const Offset(400, 300) + Offset(50, 25) * zoom);
        await tester.pump();
      }

      await draw(1, InkTool.pen);
      await draw(2, InkTool.pen);
      await draw(1, InkTool.navigate);
      expect(ink.strokes(2).map((s) => s.points.single), [
        const Offset(750, 750),
        const Offset(750, 750),
      ]);
    },
  );

  test('PNG export paints over source pixels at original size', () async {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawColor(Colors.white, ui.BlendMode.src);
    final image = await recorder.endRecording().toImage(100, 150);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final ink = InkDocument()
      ..begin(1, const Offset(500, 750), InkTool.pen, Colors.black, 100)
      ..finish();
    final output = await exportImage(png!.buffer.asUint8List(), ink);
    final codec = await ui.instantiateImageCodec(output);
    final result = (await codec.getNextFrame()).image;
    expect(result.width, 100);
    expect(result.height, 150);
    final pixels = await result.toByteData();
    expect(pixels!.getUint8(0), 255);
    expect(pixels.getUint8(4 * (75 * 100 + 50)), 0);
    result.dispose();
    codec.dispose();
  });

  test(
    'flattened PDF preserves page dimensions and marks only page two',
    () async {
      await initPdfrxForTest(Directory.systemTemp.path);
      final source = pw.Document();
      for (final height in [120.0, 150.0]) {
        source.addPage(
          pw.Page(
            pageFormat: PdfPageFormat(100, height),
            margin: pw.EdgeInsets.zero,
            build: (_) => pw.SizedBox(),
          ),
        );
      }
      final original = await PdfDocument.openData(await source.save());
      addTearDown(original.dispose);
      final ink = InkDocument()
        ..begin(2, const Offset(500, 750), InkTool.pen, Colors.black, 100)
        ..finish();
      final bytes = await exportPdf(
        original.pages,
        ink,
        cancelled: () => false,
      );
      final output = await PdfDocument.openData(bytes);
      addTearDown(output.dispose);
      expect(output.pages.map((p) => p.height), [120, 150]);
      for (final page in output.pages) {
        final image = (await page.render())!;
        expect(
          image.pixels[4 * (75 * 100 + 50)],
          page.pageNumber == 1 ? 255 : 0,
        );
        image.dispose();
      }
    },
  );

  test('appended board pages keep their separate ink when exported', () async {
    await initPdfrxForTest(Directory.systemTemp.path);
    final original = await PdfDocument.openData(
      await boardPdf(BoardTemplate.blank),
    );
    final board = await PdfDocument.openData(
      await boardPdf(BoardTemplate.squared),
    );
    addTearDown(board.dispose);
    addTearDown(original.dispose);
    original.pages = [...original.pages, board.pages.single];
    final ink = InkDocument()
      ..begin(2, const Offset(500, 250), InkTool.pen, Colors.black, 40)
      ..finish();
    final output = await PdfDocument.openData(
      await exportPdf(original.pages, ink, cancelled: () => false),
    );
    addTearDown(output.dispose);
    expect(output.pages, hasLength(2));
    for (final page in output.pages) {
      final image = (await page.render())!;
      expect(
        image.pixels[4 * (200 * 800 + 400)],
        page.pageNumber == 1 ? 255 : 0,
      );
      image.dispose();
    }
  });

  testWidgets('stylus mode passes finger touches to the viewer beneath', (
    tester,
  ) async {
    final ink = InkDocument();
    var panned = Offset.zero;
    var detected = 0;
    Future<void> show({required bool penOnly}) => tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onPanUpdate: (d) => panned += d.delta,
                child: const ColoredBox(color: Colors.white),
              ),
            ),
            Positioned.fill(
              child: InkLayer(
                document: ink,
                page: 1,
                tool: InkTool.pen,
                color: Colors.black,
                width: 4,
                penOnly: penOnly,
                onTouch: forwardBeneathInk,
                onStylus: () => detected++,
              ),
            ),
          ],
        ),
      ),
    );

    await show(penOnly: false);
    final stylus = await tester.startGesture(
      const Offset(100, 100),
      kind: ui.PointerDeviceKind.stylus,
    );
    await stylus.moveBy(const Offset(50, 0));
    await stylus.up();
    expect(detected, 1);
    expect(ink.strokes(1), hasLength(1));

    await show(penOnly: true);
    await tester.timedDrag(
      find.byType(InkLayer),
      const Offset(0, 80),
      const Duration(milliseconds: 200),
    );
    expect(panned.dy, greaterThan(40));
    expect(ink.strokes(1), hasLength(1), reason: 'fingers do not draw');
    final pen = await tester.startGesture(
      const Offset(100, 200),
      kind: ui.PointerDeviceKind.stylus,
    );
    final before = panned;
    await pen.moveBy(const Offset(0, 50));
    await pen.up();
    expect(panned, before, reason: 'the pen does not pan');
    expect(ink.strokes(1), hasLength(2));
    expect(detected, 1);

    // Touchpad scrolling navigates with any tool, even outside stylus mode.
    await show(penOnly: false);
    final trackpad = TestPointer(9, ui.PointerDeviceKind.trackpad);
    final scrolled = panned;
    await tester.sendEventToBinding(
      trackpad.panZoomStart(const Offset(100, 100)),
    );
    for (var y = 10.0; y <= 60; y += 10) {
      await tester.sendEventToBinding(
        trackpad.panZoomUpdate(const Offset(100, 100), pan: Offset(0, y)),
      );
    }
    await tester.sendEventToBinding(trackpad.panZoomEnd());
    expect(panned.dy, greaterThan(scrolled.dy + 20));
    expect(ink.strokes(1), hasLength(2));
  });

  testWidgets('select strokes by lasso or tap, move them and add space', (
    tester,
  ) async {
    final ink = InkDocument();
    final selection = InkSelection();
    addTearDown(selection.dispose);
    for (final y in [200.0, 600.0]) {
      ink.begin(1, Offset(200, y), InkTool.pen, Colors.black, 4);
      ink.move(Offset(400, y));
      ink.finish();
    }
    final [top, bottom] = ink.strokes(1).toList();
    Future<void> show(InkTool tool) => tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          // One logical pixel per page unit.
          child: SizedBox(
            width: 1000,
            height: 800,
            child: InkLayer(
              document: ink,
              page: 1,
              tool: tool,
              color: Colors.black,
              width: 4,
              selection: selection,
            ),
          ),
        ),
      ),
    );
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await show(InkTool.select);
    // Lasso around the upper stroke only.
    final lasso = await tester.startGesture(const Offset(150, 150));
    for (final p in const [
      Offset(450, 150),
      Offset(450, 250),
      Offset(150, 250),
      Offset(150, 160),
    ]) {
      await lasso.moveTo(p);
    }
    await lasso.up();
    expect(selection.on(ink, 1), [top]);

    // Dragging inside the selection moves it as one undo step.
    await tester.dragFrom(const Offset(300, 200), const Offset(0, 100));
    expect(ink.strokes(1).first.points.first, const Offset(200, 300));
    expect(ink.strokes(1).last, same(bottom));
    expect(selection.on(ink, 1).single.bounds.top, closeTo(298, 1));

    // Tapping elsewhere on a stroke selects that one instead.
    await tester.tapAt(const Offset(300, 600));
    expect(selection.on(ink, 1), [bottom]);

    // Space below a line pushes only what starts beneath it.
    await show(InkTool.space);
    await tester.dragFrom(const Offset(500, 450), const Offset(0, 120));
    expect(ink.strokes(1).first.points.first.dy, 300);
    expect(ink.strokes(1).last.points.first.dy, 720);
    ink.undo();
    expect(ink.strokes(1).last, same(bottom));
    ink.undo();
    expect(ink.strokes(1).first, same(top));
  });

  test('page layout changes share undo history and survive window handoff', () {
    final ink = InkDocument()..initLayout(const PageLayout(order: [1, 2, 3]));
    expect(ink.canUndo, isFalse, reason: 'restoring is not an edit');
    ink.begin(2, Offset.zero, InkTool.pen, Colors.red, 4);
    ink.finish();
    ink.changeLayout(const PageLayout(order: [1, 3], companions: {1: 3}));
    ink.changeLayout(const PageLayout(order: [3, 1], companions: {1: 3}));
    ink.undo();
    final json =
        jsonDecode(jsonEncode(ink.windowState())) as Map<String, dynamic>;
    final moved = InkDocument.fromWindow(json);
    expect(moved.layout!.order, [1, 3]);
    expect(moved.layout!.companions, {1: 3});
    moved.redo();
    expect(moved.layout!.order, [3, 1]);
    moved
      ..undo()
      ..undo();
    expect(moved.layout!.order, [1, 2, 3]);
    expect(moved.strokes(2), hasLength(1), reason: 'removed pages keep ink');
    moved.undo();
    expect(moved.strokes(2), isEmpty);
  });

  test('removed pages are left out of the export', () async {
    await initPdfrxForTest(Directory.systemTemp.path);
    final source = pw.Document();
    for (final width in [100.0, 120.0, 140.0]) {
      source.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(width, 150),
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.SizedBox(),
        ),
      );
    }
    final bytes = await exportSavedAnnotations(
      await source.save(),
      AnnotationData(
        pages: const {},
        boards: const [],
        order: AnnotationData.normalizeOrder([3, 1], 3),
      ),
      isPdf: true,
      cancelled: () => false,
    );
    final output = await PdfDocument.openData(bytes);
    addTearDown(output.dispose);
    expect(output.pages.map((p) => p.width), [140, 100]);
  });

  testWidgets('a second finger turns drawing into pan and zoom', (
    tester,
  ) async {
    final ink = InkDocument();
    final scales = <double>[];
    var focal = Offset.zero;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onScaleUpdate: (d) {
                  scales.add(d.scale);
                  focal = d.focalPoint;
                },
                child: const ColoredBox(color: Colors.white),
              ),
            ),
            Positioned.fill(
              child: InkLayer(
                document: ink,
                page: 1,
                tool: InkTool.pen,
                color: Colors.black,
                width: 4,
                onTouch: forwardBeneathInk,
              ),
            ),
          ],
        ),
      ),
    );
    final first = await tester.startGesture(const Offset(200, 200));
    await first.moveBy(const Offset(20, 0));
    expect(ink.drawing, isTrue);
    final second = await tester.startGesture(const Offset(300, 200));
    expect(ink.drawing, isFalse);
    expect(ink.hasInk, isFalse, reason: 'the started stroke is dropped');
    for (var i = 0; i < 5; i++) {
      await first.moveBy(const Offset(-10, 0));
      await second.moveBy(const Offset(10, 0));
    }
    await first.up();
    await second.up();
    expect(scales.last, greaterThan(1.2));
    expect(focal.dy, closeTo(200, 1));
    expect(ink.hasInk, isFalse);

    // Single fingers draw again afterwards.
    await tester.dragFrom(const Offset(100, 100), const Offset(40, 0));
    expect(ink.strokes(1), hasLength(1));
  });

  testWidgets('a flat hand erases with its contact size', (tester) async {
    final ink = InkDocument();
    for (final y in [100.0, 130.0, 400.0]) {
      ink.begin(1, Offset(100, y), InkTool.pen, Colors.black, 4);
      ink.move(Offset(700, y));
      ink.finish();
    }
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Future<void> show({required bool penOnly}) => tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 1000,
            height: 800,
            child: InkLayer(
              document: ink,
              page: 1,
              tool: InkTool.pen,
              color: Colors.black,
              width: 4,
              penOnly: penOnly,
            ),
          ),
        ),
      ),
    );
    const kind = ui.PointerDeviceKind.touch;
    Future<void> wipe(
      int pointer,
      double from,
      double to, {
      double? down,
    }) async {
      await tester.sendEventToBinding(
        PointerDownEvent(
          pointer: pointer,
          kind: kind,
          position: Offset(from, 115),
          radiusMajor: down ?? 60,
        ),
      );
      for (final x in [from + 1, to]) {
        await tester.sendEventToBinding(
          PointerMoveEvent(
            pointer: pointer,
            kind: kind,
            position: Offset(x, 116),
            radiusMajor: 60,
          ),
        );
      }
      await tester.sendEventToBinding(
        PointerUpEvent(pointer: pointer, kind: kind, position: Offset(to, 116)),
      );
      await tester.pump();
    }

    // The fingertips land first, then the hand presses flat.
    await show(penOnly: false);
    await wipe(40, 400, 500, down: 8);
    var strokes = ink.strokes(1).toList();
    expect(strokes, hasLength(5), reason: 'both nearby lines are cut');
    expect(strokes.where((s) => s.points.first.dy == 400), hasLength(1));
    for (final stroke in strokes.where((s) => s.points.first.dy < 200)) {
      expect(stroke.points.every((p) => p.dx < 345 || p.dx > 555), isTrue);
    }
    ink.undo();
    expect(ink.strokes(1), hasLength(3));

    // In stylus mode a hand that lands flat erases too.
    await show(penOnly: true);
    await wipe(41, 200, 260);
    strokes = ink.strokes(1).toList();
    expect(strokes, hasLength(5));
    // A fingertip there only navigates.
    await wipe(42, 600, 650, down: 8);
    expect(ink.strokes(1), hasLength(5));
  });

  test('shapes snap, survive saving and leave nothing after a tap', () {
    final ink = InkDocument();
    void drag(InkShape shape, Offset from, Offset to) => ink
      ..begin(1, from, InkTool.shape, Colors.red, 2, shape: shape)
      ..move(from + const Offset(1, 1))
      ..move(to)
      ..finish();

    drag(InkShape.line, const Offset(10, 10), const Offset(200, 14));
    expect(ink.strokes(1).single.points.last.dy, closeTo(10, 1e-9));
    drag(InkShape.rectangle, const Offset(300, 300), const Offset(200, 205));
    expect(ink.strokes(1).last.points.toSet(), {
      const Offset(200, 200),
      const Offset(300, 200),
      const Offset(300, 300),
      const Offset(200, 300),
    });
    drag(InkShape.arrow, const Offset(10, 50), const Offset(200, 120));
    drag(InkShape.ellipse, const Offset(10, 50), const Offset(200, 120));
    expect(ink.strokes(1), hasLength(4));
    final ellipse = ink.strokes(1).last;
    final copy = InkItem.fromJson(ellipse.toJson()) as InkStroke;
    expect(copy.points, ellipse.points);
    expect(copy.smooth, isFalse);

    ink
      ..begin(1, const Offset(5, 5), InkTool.shape, Colors.red, 2)
      ..finish();
    expect(ink.strokes(1), hasLength(4));
    ink.undo();
    expect(ink.strokes(1), hasLength(3));
  });

  test('freehand strokes are recognized only when they are clear', () {
    Offset wobble(int i) => Offset(i.isEven ? 2 : -2, i % 3 - 1);
    expect(
      recognizeShape([
        for (var i = 0; i <= 20; i++) Offset(i * 10, i * 4) + wobble(i),
      ])?.shape,
      InkShape.line,
    );
    expect(
      recognizeShape([
        for (var i = 0; i <= 40; i++)
          Offset.fromDirection(i * math.pi / 20, 80) + wobble(i),
      ])?.shape,
      InkShape.ellipse,
    );
    expect(
      recognizeShape([
        for (var i = 0; i < 10; i++) Offset(i * 20, 0) + wobble(i),
        for (var i = 0; i < 10; i++) Offset(200, i * 12) + wobble(i),
        for (var i = 0; i < 10; i++) Offset(200 - i * 20, 120) + wobble(i),
        for (var i = 0; i < 10; i++) Offset(0, 120 - i * 12) + wobble(i),
      ])?.shape,
      InkShape.rectangle,
    );
    // Small letters, zigzags and open curves stay handwriting.
    expect(recognizeShape(const [Offset.zero, Offset(0, 40)]), isNull);
    expect(
      recognizeShape([
        for (var i = 0; i <= 40; i++)
          Offset.fromDirection(i * math.pi / 20, 12),
      ]),
      isNull,
    );
    expect(
      recognizeShape([
        for (var i = 0; i <= 10; i++) Offset(i * 20, i.isEven ? 0 : 60),
      ]),
      isNull,
    );
    expect(
      recognizeShape([
        for (var i = 0; i <= 20; i++)
          Offset.fromDirection(i * math.pi / 20, 80),
      ]),
      isNull,
    );
  });

  testWidgets('holding still straightens and the pointer leaves no ink', (
    tester,
  ) async {
    final ink = InkDocument();
    Widget layer(InkTool tool) => MaterialApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 500,
          height: 500,
          child: InkLayer(
            document: ink,
            page: 1,
            tool: tool,
            color: Colors.red,
            width: 2,
          ),
        ),
      ),
    );
    Future<void> draw({required bool hold}) async {
      final gesture = await tester.startGesture(const Offset(50, 50));
      for (var i = 1; i <= 10; i++) {
        await gesture.moveBy(Offset(20, i.isEven ? 2 : -2));
        await tester.pump(const Duration(milliseconds: 20));
      }
      if (hold) await tester.pump(const Duration(milliseconds: 700));
      await gesture.up();
      await tester.pump();
    }

    await tester.pumpWidget(layer(InkTool.pen));
    await draw(hold: false);
    expect(ink.strokes(1).single.points.length, greaterThan(5));
    await draw(hold: true);
    expect(ink.strokes(1).last.points, hasLength(2));
    ink.undo();
    expect(ink.strokes(1), hasLength(2), reason: 'freehand stroke is back');
    expect(ink.strokes(1).last.points.length, greaterThan(5));
    ink.undo();
    expect(ink.strokes(1), hasLength(1));

    await tester.pumpWidget(layer(InkTool.laser));
    final trail = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is LaserPainter,
    );
    LaserTrail laser() =>
        (tester.widget<CustomPaint>(trail).painter! as LaserPainter).trail;
    await draw(hold: false);
    expect(laser().isEmpty, isFalse);
    expect(ink.strokes(1), hasLength(1));
    await tester.pumpAndSettle();
    expect(laser().isEmpty, isTrue);
  });

  testWidgets('the pointer trail is one even line without dots', (
    tester,
  ) async {
    final trail = LaserTrail(tester);
    for (var i = 0; i <= 10; i++) {
      trail.add(Offset(20 + i * 16, 50), start: i == 0);
      await tester.pump(const Duration(milliseconds: 40));
    }
    final recorder = ui.PictureRecorder();
    LaserPainter(trail).paint(Canvas(recorder), const Size(200, 100));
    final pixels = await tester.runAsync(() async {
      final image = await recorder.endRecording().toImage(200, 100);
      final data = await image.toByteData();
      image.dispose();
      return data!;
    });
    for (var x = 24; x < 176; x++) {
      expect(pixels!.getUint8((50 * 200 + x) * 4 + 3), 255, reason: 'x $x');
    }
    trail.dispose();
  });
}
