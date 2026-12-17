import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'ink.dart';

class InkLayer extends StatefulWidget {
  const InkLayer({
    required this.document,
    required this.page,
    required this.tool,
    required this.color,
    required this.width,
    this.penOnly = false,
    super.key,
  });

  final InkDocument document;
  final int page;
  final InkTool tool;
  final Color color;
  final double width;
  final bool penOnly;

  @override
  State<InkLayer> createState() => _InkLayerState();
}

class _InkLayerState extends State<InkLayer> {
  int? _pointer;

  double? _pressure(PointerEvent e) {
    final range = e.pressureMax - e.pressureMin;
    if (e.kind != PointerDeviceKind.stylus ||
        range <= 0 ||
        !range.isFinite ||
        !e.pressure.isFinite) {
      return null;
    }
    return ((e.pressure - e.pressureMin) / range).clamp(0, 1).toDouble();
  }

  Offset _point(PointerEvent event) =>
      event.localPosition * (pageWidth / context.size!.width);

  @override
  Widget build(BuildContext context) {
    final doc = widget.document;
    return IgnorePointer(
      ignoring: widget.tool == InkTool.navigate,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          if (doc.drawing ||
              widget.tool == InkTool.images ||
              (widget.penOnly && event.kind == PointerDeviceKind.touch)) {
            return;
          }
          final erase =
              event.kind == PointerDeviceKind.invertedStylus ||
              (event.kind == PointerDeviceKind.stylus &&
                  event.buttons & kPrimaryStylusButton != 0);
          if (!erase && event.buttons & kPrimaryButton == 0) return;
          _pointer = event.pointer;
          doc.begin(
            widget.page,
            _point(event),
            erase ? InkTool.eraser : widget.tool,
            widget.color,
            widget.width,
            pressure: _pressure(event),
          );
        },
        onPointerMove: (event) {
          if (_pointer == event.pointer) {
            doc.move(_point(event), pressure: _pressure(event));
          }
        },
        onPointerUp: (event) {
          if (_pointer != event.pointer) return;
          _pointer = null;
          doc.move(_point(event));
          doc.finish();
        },
        onPointerCancel: (event) {
          if (_pointer != event.pointer) return;
          _pointer = null;
          doc.finish(cancel: true);
        },
        child: Stack(
          alignment: Alignment.topLeft,
          fit: StackFit.expand,
          children: [
            ListenableBuilder(
              listenable: doc,
              builder: (_, _) => LayoutBuilder(
                builder: (_, constraints) => Stack(
                  alignment: Alignment.topLeft,
                  children: [
                    for (final image in doc.images(widget.page))
                      _Photo(
                        key: ObjectKey(image),
                        image: image,
                        pageSize: constraints.biggest,
                        editing: widget.tool == InkTool.images,
                        update: (next) => doc.editImage(
                          widget.page,
                          previous: image,
                          next: next,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            for (final live in [false, true])
              IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _InkPainter(doc, widget.page, live),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.document, this.page, this.live)
    : super(
        repaint: live
            ? Listenable.merge([document, document.motion])
            : document,
      );
  final InkDocument document;
  final int page;
  final bool live;

  @override
  void paint(Canvas canvas, Size size) => paintInk(
    canvas,
    size,
    live ? [?document.active(page)] : document.committed(page),
    live: live,
  );

  @override
  bool shouldRepaint(_InkPainter oldDelegate) =>
      oldDelegate.document != document ||
      oldDelegate.page != page ||
      oldDelegate.live != live;
}

class _Photo extends StatefulWidget {
  const _Photo({
    super.key,
    required this.image,
    required this.pageSize,
    required this.editing,
    required this.update,
  });
  final PlacedImage image;
  final Size pageSize;
  final bool editing;
  final ValueChanged<PlacedImage?> update;
  @override
  State<_Photo> createState() => _PhotoState();
}

class _PhotoState extends State<_Photo> {
  Rect? preview;
  double get scale => widget.pageSize.width / pageWidth;

  void drag(DragUpdateDetails event, {bool resize = false}) {
    final rect = preview ?? widget.image.bounds;
    final delta = event.delta / scale;
    final bottom = widget.pageSize.height / scale;
    setState(() {
      if (resize) {
        final ratio = rect.width / rect.height;
        final maxWidth = math.min(
          pageWidth - rect.left,
          (bottom - rect.top) * ratio,
        );
        final width =
            (rect.width +
                    (delta.dx + delta.dy / ratio) / (1 + 1 / (ratio * ratio)))
                .clamp(math.min(60 / scale, maxWidth), maxWidth)
                .toDouble();
        preview = rect.topLeft & Size(width, width / ratio);
      } else {
        preview =
            Offset(
              (rect.left + delta.dx).clamp(
                0.0,
                math.max(0.0, pageWidth - rect.width),
              ),
              (rect.top + delta.dy).clamp(
                0.0,
                math.max(0.0, bottom - rect.height),
              ),
            ) &
            rect.size;
      }
    });
  }

  void finish(DragEndDetails event) {
    if (preview != null && preview != widget.image.bounds) {
      widget.update(PlacedImage(widget.image.png, preview!));
    }
    setState(() => preview = null);
  }

  @override
  Widget build(BuildContext context) {
    final bounds = preview ?? widget.image.bounds;
    final color = Theme.of(context).colorScheme.primary;
    Widget handle(IconData icon) => ColoredBox(
      color: color,
      child: SizedBox.square(
        dimension: 28,
        child: Icon(
          icon,
          size: 18,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      ),
    );
    return Positioned.fromRect(
      rect: Rect.fromPoints(bounds.topLeft * scale, bounds.bottomRight * scale),
      child: Stack(
        alignment: Alignment.topLeft,
        fit: StackFit.expand,
        children: [
          GestureDetector(
            dragStartBehavior: DragStartBehavior.down,
            onPanUpdate: widget.editing ? drag : null,
            onPanEnd: widget.editing ? finish : null,
            onPanCancel: widget.editing
                ? () => setState(() => preview = null)
                : null,
            child: Image.memory(
              widget.image.png,
              fit: BoxFit.fill,
              errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
            ),
          ),
          if (widget.editing) ...[
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: color, width: 2),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              child: Tooltip(
                message: 'delete'.tr(),
                child: GestureDetector(
                  onTap: () => widget.update(null),
                  child: handle(Icons.close),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                dragStartBehavior: DragStartBehavior.down,
                onPanUpdate: (event) => drag(event, resize: true),
                onPanEnd: finish,
                onPanCancel: () => setState(() => preview = null),
                child: handle(Icons.open_in_full),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
