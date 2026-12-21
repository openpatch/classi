import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

enum BoardTemplate { blank, squared, ruled, dotted }

List<PopupMenuEntry<BoardTemplate>> boardOptions() => [
  for (final template in BoardTemplate.values)
    PopupMenuItem(value: template, child: Text('ink_${template.name}'.tr())),
];

/// A landscape page with the same dimensions in the viewer and in exports.
Future<Uint8List> boardPdf(BoardTemplate template) {
  final document = pw.Document();
  const width = 800.0;
  const height = 450.0;
  document.addPage(
    pw.Page(
      pageFormat: const PdfPageFormat(width, height),
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.CustomPaint(
        size: const PdfPoint(width, height),
        painter: (canvas, size) {
          if (template == BoardTemplate.blank) return;
          canvas.setLineWidth(.6);
          canvas.setStrokeColor(PdfColors.blueGrey200);
          canvas.setFillColor(PdfColors.blueGrey300);
          for (double y = 15; y < height; y += 20) {
            if (template == BoardTemplate.dotted) {
              for (double x = 20; x < width; x += 20) {
                canvas.drawEllipse(x, y, 1, 1);
              }
            } else {
              canvas.drawLine(0, y, width, y);
            }
          }
          if (template == BoardTemplate.squared) {
            for (double x = 20; x < width; x += 20) {
              canvas.drawLine(x, 0, x, height);
            }
          }
          if (template == BoardTemplate.dotted) {
            canvas.fillPath();
          } else {
            canvas.strokePath();
          }
        },
      ),
    ),
  );
  return document.save();
}
