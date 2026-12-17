import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import 'annotation_data.dart';
import 'board.dart';
import 'ink.dart';

Future<Uint8List> _flatten(ui.Image image, InkDocument ink, int page) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawImage(image, ui.Offset.zero, ui.Paint());
  final scale = image.width / pageWidth;
  for (final placed in ink.images(page)) {
    final codec = await ui.instantiateImageCodec(placed.png);
    try {
      final frame = await codec.getNextFrame();
      final photo = frame.image;
      try {
        canvas.drawImageRect(
          photo,
          ui.Rect.fromLTWH(
            0,
            0,
            photo.width.toDouble(),
            photo.height.toDouble(),
          ),
          ui.Rect.fromPoints(
            placed.bounds.topLeft * scale,
            placed.bounds.bottomRight * scale,
          ),
          ui.Paint()..filterQuality = ui.FilterQuality.medium,
        );
      } finally {
        photo.dispose();
      }
    } finally {
      codec.dispose();
    }
  }
  paintInk(
    canvas,
    ui.Size(image.width.toDouble(), image.height.toDouble()),
    ink.strokes(page),
  );
  final picture = recorder.endRecording();
  try {
    final result = await picture.toImage(image.width, image.height);
    try {
      final bytes = await result.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('PNG encoding failed');
      return Uint8List.sublistView(bytes);
    } finally {
      result.dispose();
    }
  } finally {
    picture.dispose();
  }
}

Future<Uint8List> exportImage(Uint8List source, InkDocument ink) async {
  final codec = await ui.instantiateImageCodec(source);
  try {
    final frame = await codec.getNextFrame();
    try {
      return await _flatten(frame.image, ink, 1);
    } finally {
      frame.image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

/// Rasterize each page independently so the source PDF is never embedded.
/// [ids] names the ink page of each entry of [pages] when they were
/// reordered; by default the workspace page number is used.
Future<Uint8List> exportPdf(
  List<PdfPage> pages,
  InkDocument ink, {
  required bool Function() cancelled,
  List<int>? ids,
}) async {
  final output = pw.Document();
  for (final (index, source) in pages.indexed) {
    if (cancelled()) throw StateError('Export cancelled');
    // Appended board pages have a workspace number distinct from their
    // original one-page document. Preserve it when rendering the overlay.
    final id = ids?[index] ?? source.pageNumber;
    final page = source.isLoaded ? source : await source.ensureLoaded();
    final scale = math.min(2.0, 2400 / math.max(page.width, page.height));
    final rendered = await page.render(
      fullWidth: page.width * scale,
      fullHeight: page.height * scale,
      backgroundColor: 0xffffffff,
    );
    if (rendered == null) {
      throw StateError('Could not render page ${page.pageNumber}');
    }
    late final Uint8List png;
    try {
      final image = await rendered.createImage();
      try {
        png = await _flatten(image, ink, id);
      } finally {
        image.dispose();
      }
    } finally {
      rendered.dispose();
    }
    final background = pw.MemoryImage(png);
    output.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(page.width, page.height),
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(
          background,
          width: page.width,
          height: page.height,
          fit: pw.BoxFit.fill,
        ),
      ),
    );
  }
  return output.save();
}

/// Exporting from the attachment list must include ink just like the editor.
Future<Uint8List> exportSavedAnnotations(
  Uint8List source,
  AnnotationData data, {
  required bool isPdf,
  required bool Function() cancelled,
}) async {
  final ink = InkDocument(data.pages);
  final documents = <PdfDocument>[];
  try {
    if (!isPdf) return await exportImage(source, ink);
    await pdfrxFlutterInitialize();
    final document = await PdfDocument.openData(source);
    documents.add(document);
    for (final template in data.boards) {
      documents.add(await PdfDocument.openData(await boardPdf(template)));
    }
    final pages = [
      ...document.pages,
      for (final board in documents.skip(1)) board.pages.single,
    ];
    final order = data.order;
    if (order != null && order.any((id) => id > pages.length)) {
      throw const FormatException('Page order does not match');
    }
    return await exportPdf(
      order == null ? pages : [for (final id in order) pages[id - 1]],
      ink,
      cancelled: cancelled,
      ids: order ?? [for (var id = 1; id <= pages.length; id++) id],
    );
  } finally {
    ink.dispose();
    for (final document in documents) {
      await document.dispose();
    }
  }
}
