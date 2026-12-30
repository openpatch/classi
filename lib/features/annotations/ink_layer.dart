import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'ink.dart';
import 'ink_shapes.dart';
import 'laser_trail.dart';
import 'selection.dart';

/// Sends a touch to whatever lies beneath the ink layers, such as the PDF
/// viewer, so it pans and zooms as if the layers were not there. Its
/// recognizers join the gesture arena for this pointer and receive the
/// following moves through the pointer router.
void forwardBeneathInk(PointerEvent event) {
  final binding = WidgetsBinding.instance;
  // A finger that was drawing joins later; give it its own closed arena.
  final late = _lateDowns[event] == true;
  final normal = HitTestResult();
  binding.hitTestInView(normal, event.position, event.viewId);
  final beneath = HitTestResult();
  _RenderInkGate.open = true;
  try {
    binding.hitTestInView(beneath, event.position, event.viewId);
  } finally {
    _RenderInkGate.open = false;
  }
  final reached = {for (final entry in normal.path) entry.target};
  for (final entry in beneath.path) {
    if (reached.contains(entry.target)) continue;
    entry.target.handleEvent(event.transformed(entry.transform), entry);
  }
  if (late) {
    // Recognizers learn about a pointer from its routed down event.
    binding.pointerRouter.route(event);
    binding.gestureArena.close(event.pointer);
  }
}

final _lateDowns = Expando<bool>();

/// Touches shared by the ink layers of all pages: a second finger anywhere
/// turns the drawing finger into navigation too.
class InkTouches {
  ({int pointer, int device, Offset position, VoidCallback cancel})? drawing;
  final navigating = <int>{};
}

/// A flat hand or fist reports a much larger contact than a fingertip, on
/// boards whose touch driver reports contact sizes.
const palmRadius = 40.0;

class _InkGate extends SingleChildRenderObjectWidget {
  const _InkGate({required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderInkGate();
}

class _RenderInkGate extends RenderProxyBox {
  static bool open = false;
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !open && super.hitTest(result, position: position);
}

class InkLayer extends StatefulWidget {
  const InkLayer({
    required this.document,
    required this.page,
    required this.tool,
    required this.color,
    required this.width,
    this.penOnly = false,
    this.eraserMode = EraserMode.split,
    this.shape = InkShape.line,
    this.onWheel,
    this.onTouch,
    this.onStylus,
    this.selection,
    this.touches,
    super.key,
  });

  /// Shared across pages so two fingers on different pages still navigate.
  final InkTouches? touches;

  /// Shared with the editor so it can delete or recolor the selection.
  final InkSelection? selection;

  /// Receives touchpad pan and pinch gestures, and in stylus mode finger
  /// touches, instead of drawing them.
  final void Function(PointerEvent)? onTouch;

  /// Called when a stylus touches the page outside stylus mode.
  final VoidCallback? onStylus;

  /// Receives mouse wheel events, which this layer otherwise hides from the
  /// viewer underneath while drawing.
  final void Function(PointerSignalEvent)? onWheel;
  final EraserMode eraserMode;
  final InkShape shape;
  final InkDocument document;
  final int page;
  final InkTool tool;
  final Color color;
  final double width;
  final bool penOnly;

  @override
  State<InkLayer> createState() => _InkLayerState();
}

enum _Drag { move, resize, lasso, space }

class _InkLayerState extends State<InkLayer>
    with SingleTickerProviderStateMixin {
  int? _pointer;
  final _guides = SelectionGuides();
  final _ownSelection = InkSelection();
  final _ownTouches = InkTouches();
  InkTouches get _touches => widget.touches ?? _ownTouches;
  // Palm erasing uses the contact size instead of the selected width.
  bool _palm = false;

  late final _laser = LaserTrail(this);
  bool _pointing = false;

  // Keeping the pen still at the end of a stroke straightens it.
  Timer? _hold;
  Offset _holdAt = Offset.zero;
  static const _holdTime = Duration(milliseconds: 600);
  static const _holdSlop = 6.0;

  void _watchHold(PointerEvent event) {
    if (_erasing ||
        (widget.tool != InkTool.pen && widget.tool != InkTool.highlighter)) {
      return;
    }
    if (_hold != null && (event.position - _holdAt).distance <= _holdSlop) {
      return;
    }
    _stopHold();
    _holdAt = event.position;
    _hold = Timer(_holdTime, () {
      if (widget.document.straighten()) HapticFeedback.selectionClick();
    });
  }

  void _stopHold() {
    _hold?.cancel();
    _hold = null;
  }

  void _cancelGesture() {
    _pointer = null;
    _pointing = false;
    _stopHold();
    if (_drag != null) {
      _endDrag(cancel: true);
    } else {
      widget.document.finish(cancel: true);
      _erasing = false;
      _palm = false;
      _cursor.value = null;
    }
  }

  /// The contact radius in page units, or null for a fingertip.
  double? _palmSize(PointerEvent event) =>
      event.kind == PointerDeviceKind.touch && event.radiusMajor >= palmRadius
      ? event.radiusMajor * _unit
      : null;

  void _startErasing(PointerEvent event, double radius) {
    final doc = widget.document;
    _erasing = true;
    _palm = true;
    _pointer = event.pointer;
    _cursor.value = (center: event.localPosition, radius: radius);
    doc.begin(
      widget.page,
      _point(event),
      InkTool.eraser,
      widget.color,
      widget.width,
      eraser: radius,
      eraserMode: EraserMode.split,
    );
  }

  InkSelection get _selection => widget.selection ?? _ownSelection;
  _Drag? _drag;
  Offset _origin = Offset.zero;
  List<InkItem> _base = const [];
  Set<InkItem> _targets = const {};
  Rect _startBounds = Rect.zero;

  /// Page units per logical pixel.
  double get _unit => pageWidth / context.size!.width;

  void _start(_Drag drag, Iterable<InkItem> targets) {
    final doc = widget.document;
    doc.beginRewrite(widget.page);
    _drag = drag;
    _base = List.of(doc.items(widget.page));
    _targets = Set.identity()..addAll(targets);
    _startBounds = boundsOf(targets) ?? Rect.zero;
  }

  void _beginSelect(Offset p, {required bool touch}) {
    final doc = widget.document;
    final selected = _selection.on(doc, widget.page);
    final bounds = boundsOf(selected);
    if (bounds != null) {
      final box = bounds.inflate(4 * _unit);
      if ((p - box.bottomRight).distance <=
          (selectionHandle + (touch ? 20 : 6)) * _unit) {
        return _start(_Drag.resize, selected);
      }
      if (box.contains(p)) return _start(_Drag.move, selected);
    }
    // Tapping an object selects it, and dragging moves it right away.
    // Fingers are less precise, so they also reach what is close by.
    for (final reach in [6.0, if (touch) 18.0]) {
      for (final item in doc.items(widget.page).reversed) {
        if (item.hits(p, reach * _unit)) {
          _selection.select(widget.page, [item]);
          return _start(_Drag.move, [item]);
        }
      }
    }
    _selection.clear();
    _drag = _Drag.lasso;
    _guides.lasso = [p];
  }

  void _beginSpace(Offset p) {
    final doc = widget.document;
    _start(_Drag.space, [
      for (final item in doc.items(widget.page))
        if (item.bounds.top >= p.dy) item,
    ]);
    _guides.space = (from: p.dy, to: p.dy);
  }

  void _dragTo(Offset p) {
    final delta = p - _origin;
    final InkItem Function(InkItem) transform;
    switch (_drag) {
      case null:
        return;
      case _Drag.lasso:
        _guides.lasso = [..._guides.lasso, p];
        return;
      case _Drag.move:
        if (delta == Offset.zero) return;
        transform = (item) => item.moved(delta);
      case _Drag.space:
        _guides.space = (from: _origin.dy, to: p.dy);
        transform = (item) => item.moved(Offset(0, delta.dy));
      case _Drag.resize:
        final b = _startBounds;
        final factor = math.max(
          .05,
          ((b.width + delta.dx) / b.width + (b.height + delta.dy) / b.height) /
              2,
        );
        transform = (item) => item.scaled(b.topLeft, factor);
    }
    final next = <InkItem>[];
    final changed = <InkItem>[];
    for (final item in _base) {
      if (_targets.contains(item)) {
        final result = transform(item);
        next.add(result);
        changed.add(result);
      } else {
        next.add(item);
      }
    }
    widget.document.rewrite(next);
    if (_drag != _Drag.space) _selection.select(widget.page, changed);
  }

  void _endDrag({bool cancel = false}) {
    final drag = _drag;
    _drag = null;
    if (drag == _Drag.lasso) {
      if (!cancel) _selectLasso(_guides.lasso);
    } else if (drag != null) {
      widget.document.finish(cancel: cancel);
      if (cancel && drag != _Drag.space) {
        _selection.select(widget.page, _targets);
      }
    }
    _base = const [];
    _targets = const {};
    _guides.clear();
  }

  /// Strokes mostly inside the lasso and images centered in it.
  void _selectLasso(List<Offset> lasso) {
    final area = Path()..addPolygon(lasso, true);
    final box = area.getBounds();
    if (box.width < 3 * _unit && box.height < 3 * _unit) return;
    final picked = [
      for (final item in widget.document.items(widget.page))
        if (switch (item) {
          PlacedImage(:final bounds) => area.contains(bounds.center),
          InkStroke(:final points) =>
            points.where(area.contains).length * 2 >= points.length,
        })
          item,
    ];
    if (picked.isNotEmpty) _selection.select(widget.page, picked);
  }

  // A null radius paints the pen dot. Eraser radii are in page units.
  final _cursor = ValueNotifier<({Offset center, double? radius})?>(null);
  bool _erasing = false;

  @override
  void didUpdateWidget(InkLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tool != oldWidget.tool) {
      _cursor.value = null;
      _stopHold();
    }
  }

  @override
  void dispose() {
    _stopHold();
    _laser.dispose();
    _guides.dispose();
    _ownSelection.dispose();
    _cursor.dispose();
    super.dispose();
  }

  bool _invertedStylus(PointerEvent e) =>
      e.kind == PointerDeviceKind.invertedStylus ||
      (e.kind == PointerDeviceKind.stylus &&
          e.buttons & kPrimaryStylusButton != 0);

  void _updateCursor(PointerEvent e) {
    final erase =
        _erasing || widget.tool == InkTool.eraser || _invertedStylus(e);
    if (!erase &&
        widget.tool != InkTool.pen &&
        widget.tool != InkTool.highlighter &&
        widget.tool != InkTool.shape &&
        widget.tool != InkTool.laser) {
      _cursor.value = null;
      return;
    }
    _cursor.value = (
      center: e.localPosition,
      radius: _palm
          ? widget.document.eraserSize
          : erase
          ? eraserRadius(widget.width)
          : null,
    );
  }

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
    return _InkGate(
      child: IgnorePointer(
        ignoring: widget.tool == InkTool.navigate,
        child: MouseRegion(
          cursor: switch (widget.tool) {
            InkTool.pen ||
            InkTool.highlighter ||
            InkTool.shape ||
            InkTool.laser ||
            InkTool.eraser => SystemMouseCursors.none,
            InkTool.space => SystemMouseCursors.resizeUpDown,
            _ => MouseCursor.defer,
          },
          onExit: (_) {
            if (!_erasing) _cursor.value = null;
          },
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerHover: _updateCursor,
            onPointerSignal: widget.onWheel,
            // Touchpad scrolling and pinching navigate with every tool.
            onPointerPanZoomStart: widget.onTouch,
            onPointerDown: (event) {
              final touch = event.kind == PointerDeviceKind.touch;
              if (event.kind == PointerDeviceKind.stylus ||
                  event.kind == PointerDeviceKind.invertedStylus) {
                if (!widget.penOnly) widget.onStylus?.call();
              }
              final touches = _touches;
              if (touch) {
                if (touches.navigating.isNotEmpty) {
                  touches.navigating.add(event.pointer);
                  widget.onTouch?.call(event);
                  return;
                }
                // A second finger: drop the first finger's stroke and let
                // both pan and zoom, whatever tool is selected.
                final first = touches.drawing;
                if (first != null && first.pointer != event.pointer) {
                  touches.drawing = null;
                  first.cancel();
                  touches.navigating.addAll([first.pointer, event.pointer]);
                  final late = PointerDownEvent(
                    pointer: first.pointer,
                    device: first.device,
                    kind: PointerDeviceKind.touch,
                    position: first.position,
                    viewId: event.viewId,
                    timeStamp: event.timeStamp,
                  );
                  _lateDowns[late] = true;
                  widget.onTouch?.call(late);
                  widget.onTouch?.call(event);
                  return;
                }
              }
              if (doc.drawing || _pointing) return;
              // A flat hand or fist erases, also in stylus mode.
              if (_palmSize(event) case final size?) {
                _startErasing(event, size);
                _track(event);
                return;
              }
              if (widget.penOnly && touch) {
                widget.onTouch?.call(event);
                return;
              }
              final erase = _invertedStylus(event);
              if (!erase && event.buttons & kPrimaryButton == 0) return;
              _pointer = event.pointer;
              _track(event);
              if (!erase &&
                  (widget.tool == InkTool.select ||
                      widget.tool == InkTool.space)) {
                _origin = _point(event);
                widget.tool == InkTool.select
                    ? _beginSelect(_origin, touch: touch)
                    : _beginSpace(_origin);
                return;
              }
              if (!erase && widget.tool == InkTool.laser) {
                _pointing = true;
                _updateCursor(event);
                _laser.add(event.localPosition, start: true);
                return;
              }
              final tool = erase ? InkTool.eraser : widget.tool;
              _erasing = tool == InkTool.eraser;
              _updateCursor(event);
              doc.begin(
                widget.page,
                _point(event),
                tool,
                widget.color,
                widget.width,
                pressure: _pressure(event),
                eraserMode: widget.eraserMode,
                shape: widget.shape,
              );
            },
            onPointerMove: (event) {
              if (_pointer != event.pointer) return;
              final drawing = _touches.drawing;
              if (drawing?.pointer == event.pointer) {
                _touches.drawing = (
                  pointer: drawing!.pointer,
                  device: drawing.device,
                  position: event.position,
                  cancel: drawing.cancel,
                );
              }
              // A hand often lands with the fingertips and then presses flat.
              if (_palmSize(event) case final size?) {
                if (!_palm && _drag == null && !_pointing) {
                  _cancelGesture();
                  _startErasing(event, size);
                  _track(event);
                  return;
                }
                if (_palm) doc.resizeEraser(size);
              }
              if (_drag != null) {
                _dragTo(_point(event));
              } else if (_pointing) {
                _updateCursor(event);
                _laser.add(event.localPosition);
              } else {
                _updateCursor(event);
                _watchHold(event);
                doc.move(_point(event), pressure: _pressure(event));
              }
            },
            onPointerUp: (event) {
              _release(event);
              if (_pointer != event.pointer) return;
              _pointer = null;
              _stopHold();
              if (_pointing) return _end(event);
              if (_drag != null) {
                _dragTo(_point(event));
                return _endDrag();
              }
              doc.move(_point(event));
              doc.finish();
              _end(event);
            },
            onPointerCancel: (event) {
              _release(event);
              if (_pointer != event.pointer) return;
              _pointer = null;
              _stopHold();
              if (_pointing) return _end(event);
              if (_drag != null) return _endDrag(cancel: true);
              doc.finish(cancel: true);
              _end(event);
            },
            child: Stack(
              alignment: Alignment.topLeft,
              fit: StackFit.expand,
              children: [
                ListenableBuilder(
                  listenable: doc.pageChanges(widget.page),
                  builder: (_, _) => LayoutBuilder(
                    builder: (_, constraints) => Stack(
                      alignment: Alignment.topLeft,
                      children: [
                        for (final image in doc.images(widget.page))
                          _Photo(
                            key: ObjectKey(image.png),
                            image: image,
                            scale: constraints.maxWidth / pageWidth,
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
                IgnorePointer(
                  child: CustomPaint(
                    painter: SelectionPainter(
                      document: doc,
                      page: widget.page,
                      selection: _selection,
                      guides: _guides,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: LaserPainter(_laser)),
                  ),
                ),
                IgnorePointer(
                  child: CustomPaint(
                    painter: _CursorPainter(
                      _cursor,
                      widget.tool == InkTool.laser ? laserColor : widget.color,
                      Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Remembers a drawing finger so a second finger can take it over.
  void _track(PointerEvent event) {
    if (event.kind != PointerDeviceKind.touch) return;
    _touches.drawing = (
      pointer: event.pointer,
      device: event.device,
      position: event.position,
      cancel: _cancelGesture,
    );
  }

  void _release(PointerEvent event) {
    final touches = _touches;
    touches.navigating.remove(event.pointer);
    if (touches.drawing?.pointer == event.pointer) touches.drawing = null;
  }

  void _end(PointerEvent event) {
    _erasing = false;
    _palm = false;
    _pointing = false;
    // A lifted stylus may never send another hover or exit event.
    if (event.kind != PointerDeviceKind.mouse || event is PointerCancelEvent) {
      _cursor.value = null;
    } else {
      _updateCursor(event);
    }
  }
}

class _CursorPainter extends CustomPainter {
  _CursorPainter(this.cursor, this.ink, this.color) : super(repaint: cursor);
  final ValueNotifier<({Offset center, double? radius})?> cursor;
  final Color ink;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final value = cursor.value;
    if (value == null) return;
    final center = value.center;
    final radius = value.radius;
    if (radius == null) {
      canvas.drawCircle(center, 3, Paint()..color = ink);
      return;
    }
    final r = radius * size.width / pageWidth;
    canvas.drawCircle(center, r, Paint()..color = const Color(0x22ffffff));
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_CursorPainter old) =>
      old.cursor != cursor || old.ink != ink || old.color != color;
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.document, this.page, this.live)
    : super(
        repaint: live
            ? Listenable.merge([document, document.motion])
            : document.pageChanges(page),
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

/// Inserted images are moved and resized through the select tool.
class _Photo extends StatelessWidget {
  const _Photo({super.key, required this.image, required this.scale});
  final PlacedImage image;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final bounds = image.bounds;
    return Positioned.fromRect(
      rect: Rect.fromPoints(bounds.topLeft * scale, bounds.bottomRight * scale),
      child: IgnorePointer(
        child: Image.memory(
          image.png,
          fit: BoxFit.fill,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
        ),
      ),
    );
  }
}
