import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

enum BoardTemplate { blank, squared, ruled, dotted }

List<PopupMenuEntry<BoardTemplate>> boardOptions() => [
  for (final template in BoardTemplate.values)
    PopupMenuItem(
      value: template,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BoardPreview(template, width: 64),
          const SizedBox(width: 12),
          Flexible(child: Text('ink_${template.name}'.tr())),
        ],
      ),
    ),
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

/// A corner of the paper, enlarged so its pattern stays visible.
class BoardPreview extends StatelessWidget {
  const BoardPreview(this.template, {required this.width, super.key});
  final BoardTemplate template;
  final double width;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      borderRadius: BorderRadius.circular(4),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: CustomPaint(
        size: Size(width, width * 9 / 16),
        painter: _BoardPainter(template),
      ),
    ),
  );
}

class _BoardPainter extends CustomPainter {
  const _BoardPainter(this.template);
  final BoardTemplate template;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    if (template == BoardTemplate.blank) return;
    final ink = Paint()
      ..color = const Color(0xff90a4ae)
      ..strokeWidth = 1;
    final step = size.width / 8;
    for (var y = step * .75; y < size.height; y += step) {
      if (template == BoardTemplate.dotted) {
        for (var x = step / 2; x < size.width; x += step) {
          canvas.drawCircle(Offset(x, y), 1.2, ink);
        }
      } else {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), ink);
      }
    }
    if (template == BoardTemplate.squared) {
      for (var x = step / 2; x < size.width; x += step) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_BoardPainter old) => old.template != template;
}

/// A paper to choose for a new page.
class BoardCard extends StatelessWidget {
  const BoardCard({
    required this.template,
    required this.onTap,
    this.selected = false,
    super.key,
  });
  final BoardTemplate template;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 132,
      child: Material(
        color: selected ? scheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: Column(
              children: [
                BoardPreview(template, width: 116),
                const SizedBox(height: 4),
                Text('ink_${template.name}'.tr()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
