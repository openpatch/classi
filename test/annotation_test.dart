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
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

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

  test('fast eraser sweep removes crossed strokes in one undo step', () {
    final ink = InkDocument();
    for (final x in [80.0, 140.0, 300.0]) {
      ink.begin(1, Offset(x, 0), InkTool.pen, Colors.red, 4);
      ink.move(Offset(x, 200));
      ink.finish();
    }
    ink.begin(1, const Offset(0, 100), InkTool.eraser, Colors.red, 4);
    ink.move(const Offset(200, 100));
    ink.finish();
    expect(ink.strokes(1).single.points.first.dx, 300);
    ink.undo();
    expect(ink.strokes(1), hasLength(3));
  });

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
      Pdfrx.cacheDirectoryPath = Directory.systemTemp.path;
      await pdfrxFlutterInitialize();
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
    Pdfrx.cacheDirectoryPath = Directory.systemTemp.path;
    await pdfrxFlutterInitialize();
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
}
