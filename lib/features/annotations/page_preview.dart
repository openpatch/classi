import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import 'ink.dart';

/// A small picture of a page with its annotations.
class PagePreview extends StatefulWidget {
  const PagePreview({
    required this.page,
    required this.ink,
    required this.id,
    super.key,
  });

  final PdfPage page;
  final InkDocument ink;

  /// The ink page shown on top of [page].
  final int id;

  @override
  State<PagePreview> createState() => _PagePreviewState();
}

class _PagePreviewState extends State<PagePreview> {
  ui.Image? _image;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    unawaited(_render(220 * MediaQuery.devicePixelRatioOf(context)));
  }

  Future<void> _render(double longestSide) async {
    try {
      final source = widget.page;
      final page = source.isLoaded ? source : await source.ensureLoaded();
      if (!mounted) return;
      final size = Size(page.width, page.height);
      final scale = longestSide / size.longestSide;
      final rendered = await page.render(
        fullWidth: size.width * scale,
        fullHeight: size.height * scale,
        backgroundColor: 0xffffffff,
      );
      if (rendered == null) return;
      final ui.Image image;
      try {
        image = await rendered.createImage();
      } finally {
        rendered.dispose();
      }
      if (!mounted) return image.dispose();
      setState(() => _image = image);
    } catch (error) {
      // The number below the empty page still leads there.
      debugPrint('Page preview failed: $error');
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: widget.page.width / widget.page.height,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / pageWidth;
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Colors.white),
              if (_image case final image?)
                RawImage(image: image, fit: BoxFit.fill),
              for (final photo in widget.ink.images(widget.id))
                Positioned.fromRect(
                  rect: Rect.fromPoints(
                    photo.bounds.topLeft * scale,
                    photo.bounds.bottomRight * scale,
                  ),
                  child: Image.memory(
                    photo.png,
                    fit: BoxFit.fill,
                    cacheWidth: 300,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              CustomPaint(painter: _InkPreview(widget.ink, widget.id)),
            ],
          ),
        );
      },
    ),
  );
}

class _InkPreview extends CustomPainter {
  _InkPreview(this.ink, this.id) : super(repaint: ink.pageChanges(id));
  final InkDocument ink;
  final int id;

  @override
  void paint(Canvas canvas, Size size) =>
      paintInk(canvas, size, ink.strokes(id));

  @override
  bool shouldRepaint(_InkPreview old) => old.ink != ink || old.id != id;
}

/// Lets the user pick one of all pages by its picture. [pages] pairs each
/// shown page with its ink page.
Future<int?> choosePagePreview(
  BuildContext context, {
  required List<(PdfPage, int)> pages,
  required InkDocument ink,
  required int current,
  required String title,
  required String cancel,
}) => showDialog<int>(
  context: context,
  builder: (context) {
    const gap = 8.0, rowExtent = 156.0;
    final scheme = Theme.of(context).colorScheme;
    final window = MediaQuery.sizeOf(context);
    final space = (window.width - 128).clamp(200.0, 760.0);
    final fitting = (space / 170).floor().clamp(2, 4);
    final columns = pages.length.clamp(2, fitting);
    final width = space / fitting * columns;
    final rows = (pages.length / columns).ceil();
    final height = (rows * (rowExtent + gap) - gap).clamp(
      rowExtent,
      (window.height * .65).clamp(rowExtent, double.infinity),
    );
    final row = (current - 1) ~/ columns;
    final end = rows * (rowExtent + gap) - gap - height;
    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: width,
        height: height,
        child: GridView.builder(
          controller: ScrollController(
            initialScrollOffset: ((row - .5) * (rowExtent + gap)).clamp(
              0,
              end < 0 ? 0 : end,
            ),
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: rowExtent,
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
          ),
          itemCount: pages.length,
          itemBuilder: (context, index) {
            final (page, id) = pages[index];
            final selected = index + 1 == current;
            return Material(
              color: selected
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: selected
                    ? BorderSide(color: scheme.primary, width: 2)
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.pop(context, index + 1),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: PagePreview(page: page, ink: ink, id: id),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('${index + 1}'),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(cancel),
        ),
      ],
    );
  },
);
