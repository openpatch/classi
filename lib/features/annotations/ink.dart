import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

enum InkTool { navigate, pen, highlighter, eraser, images }

/// Both axes use the same units to preserve angles and round pen tips.
const pageWidth = 1000.0;

sealed class InkItem {
  const InkItem();
  Map<String, Object> toJson();

  factory InkItem.fromJson(Map<String, dynamic> item) {
    if (item['type'] == 'image') {
      return PlacedImage.fromJson(item, base64Decode(item['png'] as String));
    }
    return InkStroke.fromJson(item);
  }
}

/// Image bounds share the ink coordinate system. Moving or resizing shares
/// the same immutable PNG bytes across the undo history.
class PlacedImage extends InkItem {
  const PlacedImage(this.png, this.bounds);
  final Uint8List png;
  final Rect bounds;

  factory PlacedImage.fromJson(Map<String, dynamic> item, Uint8List bytes) {
    if (item['rect'] case [num x, num y, num w, num h]) {
      final rect = Rect.fromLTWH(
        x.toDouble(),
        y.toDouble(),
        w.toDouble(),
        h.toDouble(),
      );
      if (rect.isFinite && !rect.isEmpty && bytes.isNotEmpty) {
        return PlacedImage(bytes, rect);
      }
    }
    throw const FormatException('Invalid inserted image');
  }

  List<double> get rect => [
    bounds.left,
    bounds.top,
    bounds.width,
    bounds.height,
  ];
  @override
  Map<String, Object> toJson() => {
    'type': 'image',
    'png': base64Encode(png),
    'rect': rect,
  };
}

class InkStroke extends InkItem {
  InkStroke(
    Offset start,
    this.color,
    this.width, {
    this.smooth = false,
    this.taper = false,
    double? pressure,
  }) : points = [start],
       pressures = pressure == null ? null : [pressure];

  final bool smooth;
  final bool taper;
  final List<double>? pressures;

  void append(Offset point, double? pressure) {
    points.add(point);
    final samples = pressures;
    if (samples != null) {
      final previous = samples.last;
      samples.add(
        pressure == null ? previous : previous + .55 * (pressure - previous),
      );
    }
  }

  final Color color;
  final double width;
  final List<Offset> points;

  @override
  Map<String, Object> toJson() => {
    if (smooth) 'smooth': true,
    if (taper) 'taper': true,
    'pressure': ?pressures,
    'color': color.toARGB32(),
    'width': width,
    'points': [
      for (final p in points) [p.dx, p.dy],
    ],
  };

  factory InkStroke.fromJson(Map<String, dynamic> item) {
    final width = (item['width'] as num).toDouble();
    final color = item['color'] as int;
    if (!width.isFinite || width <= 0 || color < 0 || color > 0xffffffff) {
      throw const FormatException('Invalid pen');
    }
    final points = <Offset>[];
    for (final pair in item['points'] as List) {
      if (pair case [num x, num y] when x.isFinite && y.isFinite) {
        points.add(Offset(x.toDouble(), y.toDouble()));
      } else {
        throw const FormatException('Invalid point');
      }
    }
    if (points.isEmpty) throw const FormatException('Empty stroke');
    final pressure = (item['pressure'] as List?)
        ?.cast<num>()
        .map((p) => p.toDouble())
        .toList();
    if (pressure != null &&
        (pressure.length != points.length ||
            pressure.any((p) => !p.isFinite || p < 0 || p > 1))) {
      throw const FormatException('Invalid pressure');
    }
    final stroke = InkStroke(
      points.first,
      Color(color),
      width,
      smooth: item['smooth'] == true,
      taper: item['taper'] == true,
      pressure: pressure?.first,
    )..points.addAll(points.skip(1));
    if (pressure != null) stroke.pressures!.addAll(pressure.skip(1));
    return stroke;
  }

  bool hits(Offset point, double radius) {
    final tolerance = radius + width / 2;
    var start = points.first;
    for (final end in points) {
      final delta = end - start;
      final v = point - start;
      final t = delta.distanceSquared == 0
          ? 0.0
          : ((v.dx * delta.dx + v.dy * delta.dy) / delta.distanceSquared).clamp(
              0.0,
              1.0,
            );
      if ((v - delta * t).distance <= tolerance) return true;
      start = end;
    }
    return false;
  }
}

typedef _Edit = ({int page, List<InkItem> before, List<InkItem> after});

class InkDocument extends ChangeNotifier {
  // Pointer moves only repaint the ink. Toolbars and back navigation listen
  // to the document itself for gesture boundaries and history changes.
  final _motion = ValueNotifier<int>(0);
  Listenable get motion => _motion;
  InkStroke? active(int page) => page == _page ? _active : null;
  Iterable<InkStroke> committed(int page) =>
      (page == _page && _active != null
              ? _before
              : _pages[page] ?? const <InkItem>[])
          .whereType<InkStroke>();

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  InkDocument([Map<int, List<InkItem>> initial = const {}])
    : _pages = Map.of(initial);

  // Window transfers include undo and redo. Store each stroke only once even
  // when it is shared by many history entries. This stays out of saved files.
  Map<String, Object> windowState() {
    if (drawing) throw StateError('Cannot move a partial stroke');
    final ids = <InkItem, int>{};
    List<int> refs(List<InkItem> strokes) => [
      for (final stroke in strokes) ids.putIfAbsent(stroke, () => ids.length),
    ];
    List<Object> history(List<_Edit> edits) => [
      for (final edit in edits)
        [edit.page, refs(edit.before), refs(edit.after)],
    ];
    final images = <Uint8List, int>{};
    return {
      'pages': {
        for (final page in _pages.entries) '${page.key}': refs(page.value),
      },
      'undo': history(_undo),
      'redo': history(_redo),
      'strokes': [
        for (final item in ids.keys)
          if (item is PlacedImage)
            {
              'image': images.putIfAbsent(item.png, () => images.length),
              'rect': item.rect,
            }
          else
            item.toJson(),
      ],
      'images': [for (final bytes in images.keys) base64Encode(bytes)],
    };
  }

  factory InkDocument.fromWindow(Map<String, dynamic> state) {
    final images = (state['images'] as List)
        .cast<String>()
        .map(base64Decode)
        .toList();
    final strokes = [
      for (final item
          in (state['strokes'] as List).cast<Map<String, dynamic>>())
        if (item['image'] case final int index)
          PlacedImage.fromJson(item, images[index])
        else
          InkItem.fromJson(item),
    ];
    List<InkItem> resolve(List ids) => [
      for (final id in ids.cast<int>()) strokes[id],
    ];
    Iterable<_Edit> history(String key) => [
      for (final edit in (state[key] as List).cast<List>())
        (
          page: edit[0] as int,
          before: resolve(edit[1] as List),
          after: resolve(edit[2] as List),
        ),
    ];
    final pages = state['pages'] as Map<String, dynamic>;
    return InkDocument({
        for (final page in pages.entries)
          int.parse(page.key): resolve(page.value as List),
      })
      .._undo.addAll(history('undo'))
      .._redo.addAll(history('redo'));
  }

  final Map<int, List<InkItem>> _pages;
  int _revision = 0;
  int get revision => _revision;

  // Completed strokes are immutable. Each edit replaces a page list.
  Map<int, List<InkItem>> snapshot() {
    if (drawing) throw StateError('Cannot save a partial stroke');
    return Map.of(_pages);
  }

  final _undo = <_Edit>[];
  final _redo = <_Edit>[];
  int? _page;
  List<InkItem> _before = const [];
  InkStroke? _active;
  Offset? _last;

  List<InkItem> _items(int page) => _pages[page] ?? const [];
  Iterable<InkStroke> strokes(int page) => _items(page).whereType<InkStroke>();
  Iterable<PlacedImage> images(int page) =>
      _items(page).whereType<PlacedImage>();

  void editImage(int page, {PlacedImage? previous, PlacedImage? next}) {
    if (drawing) return;
    final before = _items(page);
    final after = [...before];
    if (previous != null) {
      final index = after.indexOf(previous);
      if (index < 0) return;
      after.removeAt(index);
      if (next != null) after.insert(index, next);
    } else if (next != null) {
      after.add(next);
    } else {
      return;
    }
    _pages[page] = after;
    _record((page: page, before: before, after: after));
    notifyListeners();
  }

  void _record(_Edit edit) {
    _revision++;
    _undo.add(edit);
    if (_undo.length > 100) _undo.removeAt(0);
    _redo.clear();
  }

  bool get hasInk => _pages.values.any((page) => page.isNotEmpty);
  bool get drawing => _page != null;
  bool get canUndo => !drawing && _undo.isNotEmpty;
  bool get canRedo => !drawing && _redo.isNotEmpty;

  void begin(
    int page,
    Offset point,
    InkTool tool,
    Color color,
    double width, {
    double? pressure,
  }) {
    if (drawing || tool == InkTool.navigate || tool == InkTool.images) return;
    _page = page;
    _before = _items(page);
    _pages[page] = [..._before];
    _last = point;
    if (tool == InkTool.eraser) {
      _erase(point);
    } else {
      final marker = tool == InkTool.highlighter;
      _active = InkStroke(
        point,
        marker ? color.withValues(alpha: .32) : color,
        marker ? width * 6 : width,
        smooth: !marker,
        taper: !marker,
        pressure: marker ? null : pressure,
      );
      _pages[page]!.add(_active!);
    }
    notifyListeners();
  }

  void _erase(Offset point) {
    _pages[_page]!.removeWhere(
      (stroke) => stroke is InkStroke && stroke.hits(point, 10),
    );
  }

  void move(Offset point, {double? pressure}) {
    if (!drawing || _last == point) return;
    if (_active != null) {
      _active!.append(point, pressure);
    } else {
      // Sample between pointer events so quick sweeps catch thin lines too.
      final steps = math.max(1, ((point - _last!).distance / 8).ceil());
      for (var i = 1; i <= steps; i++) {
        _erase(Offset.lerp(_last, point, i / steps)!);
      }
    }
    _last = point;
    if (_active == null) {
      notifyListeners();
    } else {
      _motion.value++;
    }
  }

  void finish({bool cancel = false}) {
    final page = _page;
    if (page == null) return;
    final after = _items(page);
    if (cancel || after.length == _before.length) {
      _pages[page] = _before;
    } else {
      _record((page: page, before: _before, after: after));
    }
    _active = null;
    _page = null;
    _before = const [];
    notifyListeners();
  }

  void undo() {
    if (!canUndo) return;
    _revision++;
    final edit = _undo.removeLast();
    _pages[edit.page] = edit.before;
    _redo.add(edit);
    notifyListeners();
  }

  void redo() {
    if (!canRedo) return;
    _revision++;
    final edit = _redo.removeLast();
    _pages[edit.page] = edit.after;
    _undo.add(edit);
    notifyListeners();
  }
}

const _tipScale = .5;

void paintInk(
  Canvas canvas,
  Size size,
  Iterable<InkStroke> strokes, {
  bool live = false,
}) {
  canvas.save();
  canvas.clipRect(Offset.zero & size);
  canvas.scale(size.width / pageWidth);
  for (final stroke in strokes) {
    final paint = Paint()
      ..color = stroke.color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke.width;
    if (stroke.points.length == 1) {
      // Start light on contact, but keep deliberate taps legible on release.
      final scale = live && stroke.taper ? _tipScale : 1.0;
      canvas.drawCircle(stroke.points.first, _radius(stroke, 0) * scale, paint);
    } else if (!stroke.smooth) {
      canvas.drawPath(
        Path()..addPolygon(stroke.points, false),
        paint..style = PaintingStyle.stroke,
      );
    } else {
      _paintPen(canvas, stroke, paint);
    }
  }
  canvas.restore();
}

double _radius(InkStroke stroke, int i) =>
    stroke.width * .5 * (.35 + .65 * math.sqrt(stroke.pressures?[i] ?? 1));

void _paintPen(Canvas canvas, InkStroke stroke, Paint paint) {
  final points = stroke.points;
  final ribbon = Path();
  Path? body;
  var last = points.first;
  var radius = _radius(stroke, 0);
  final length = stroke.width * 2;
  var remaining = stroke.taper ? length : 0.0;
  bool variable() => remaining > 0 || stroke.pressures != null;
  double scaled(double r) => r * (1 - (1 - _tipScale) * remaining / length);

  void segment(Offset end, double r, double nextRemaining) {
    final startRadius = scaled(radius);
    remaining = nextRemaining;
    final endRadius = scaled(r);
    final delta = end - last;
    if (delta == Offset.zero) {
      radius = r;
      return;
    }
    final n = Offset(delta.dy, -delta.dx) / delta.distance;
    ribbon
      ..addPolygon([
        last + n * startRadius,
        end + n * endRadius,
        end - n * endRadius,
        last - n * startRadius,
      ], true)
      ..addOval(Rect.fromCircle(center: last, radius: startRadius));
    last = end;
    radius = r;
  }

  // Measure the taper along the page, independent of pointer event rate.
  // Split a long first segment so a fast stroke reaches full width promptly.
  void line(Offset end, double r) {
    if (end == last) return;
    if (remaining > 0) {
      final distance = (end - last).distance;
      if (distance <= remaining) {
        segment(end, r, remaining - distance);
        return;
      }
      final t = remaining / distance;
      final atSplit = radius + (r - radius) * t;
      segment(Offset.lerp(last, end, t)!, atSplit, 0);
    }
    if (variable()) {
      segment(end, r, 0);
    } else {
      (body ??= Path()..moveTo(last.dx, last.dy)).lineTo(end.dx, end.dy);
      last = end;
    }
  }

  // Round only the neighborhood of a sample so sparse input retains
  // intentional corners. Always reach the actual tip on the last segment.
  for (var i = 1; i < points.length - 1; i++) {
    final p = points[i];
    final r = _radius(stroke, i);
    final a = math.min(.5, 3 / (points[i - 1] - p).distance);
    final b = math.min(.5, 3 / (points[i + 1] - p).distance);
    final start = Offset.lerp(p, points[i - 1], a)!;
    final end = Offset.lerp(p, points[i + 1], b)!;
    final startR = r + (_radius(stroke, i - 1) - r) * a;
    final endR = r + (_radius(stroke, i + 1) - r) * b;
    line(start, startR);
    if (variable()) {
      line((start + p * 2 + end) * .25, (startR + 2 * r + endR) * .25);
      line(end, endR);
    } else {
      (body ??= Path()..moveTo(last.dx, last.dy)).quadraticBezierTo(
        p.dx,
        p.dy,
        end.dx,
        end.dy,
      );
      last = end;
    }
  }
  line(points.last, _radius(stroke, points.length - 1));
  if (stroke.taper || stroke.pressures != null) {
    if (body == null) {
      ribbon.addOval(Rect.fromCircle(center: last, radius: scaled(radius)));
    }
    canvas.drawPath(ribbon, paint);
  }
  if (body != null) canvas.drawPath(body!, paint..style = PaintingStyle.stroke);
}
