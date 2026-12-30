import 'dart:math' as math;
import 'dart:ui';

/// Shapes are stored as ordinary strokes, so they can be erased, selected
/// and exported like handwriting.
enum InkShape { line, arrow, rectangle, ellipse }

/// The outline of [shape] dragged from [start] to [end] with a pen of
/// [width]. Nearly level, upright or diagonal lines, squares and circles
/// snap into place.
List<Offset> shapePoints(
  InkShape shape,
  Offset start,
  Offset end,
  double width,
) {
  switch (shape) {
    case InkShape.line:
      return [start, _snapAngle(start, end)];
    case InkShape.arrow:
      final tip = _snapAngle(start, end);
      final delta = tip - start;
      if (delta == Offset.zero) return [start, tip];
      final head = math.min(delta.distance * .5, 12 + width * 3);
      Offset side(double angle) =>
          tip - Offset.fromDirection(delta.direction + angle, head);
      return [start, tip, side(.5), tip, side(-.5)];
    case InkShape.rectangle:
      final rect = Rect.fromPoints(start, _snapSides(start, end));
      return _rectangle(rect);
    case InkShape.ellipse:
      return _ellipse(Rect.fromPoints(start, _snapSides(start, end)));
  }
}

List<Offset> _rectangle(Rect r) => [
  r.topLeft,
  r.topRight,
  r.bottomRight,
  r.bottomLeft,
  r.topLeft,
];

List<Offset> _ellipse(Rect r) => [
  for (var i = 0; i <= 72; i++)
    r.center +
        Offset(
          r.width / 2 * math.cos(i * math.pi / 36),
          r.height / 2 * math.sin(i * math.pi / 36),
        ),
];

Offset _snapAngle(Offset start, Offset end) {
  final delta = end - start;
  const step = math.pi / 4;
  final nearest = (delta.direction / step).round() * step;
  if ((delta.direction - nearest).abs() > .06) return end;
  final unit = Offset.fromDirection(nearest);
  return start + unit * (delta.dx * unit.dx + delta.dy * unit.dy);
}

Offset _snapSides(Offset start, Offset end) {
  final delta = end - start;
  final w = delta.dx.abs(), h = delta.dy.abs();
  final side = math.max(w, h);
  if ((w - h).abs() > side * .08) return end;
  return start + Offset(side * delta.dx.sign, side * delta.dy.sign);
}

/// The shape a freehand stroke was meant to be, or null when it resembles
/// none clearly. Letters are too small to match.
({InkShape shape, Offset start, Offset end})? recognizeShape(
  List<Offset> points,
) {
  if (points.length < 2) return null;
  final first = points.first, last = points.last;
  final chord = last - first;
  var length = 0.0;
  var left = first.dx, right = left, top = first.dy, bottom = top;
  for (var i = 1; i < points.length; i++) {
    final p = points[i];
    length += (p - points[i - 1]).distance;
    left = math.min(left, p.dx);
    right = math.max(right, p.dx);
    top = math.min(top, p.dy);
    bottom = math.max(bottom, p.dy);
  }

  final distance = chord.distance;
  if (distance >= 60 && length <= distance * 1.15) {
    final straight = points.every((p) {
      final v = p - first;
      return (v.dx * chord.dy - v.dy * chord.dx).abs() / distance <=
          distance * .06;
    });
    if (straight) return (shape: InkShape.line, start: first, end: last);
  }

  final box = Rect.fromLTRB(left, top, right, bottom);
  if (box.shortestSide < 60 ||
      distance > box.longestSide * .25 ||
      length > (box.width + box.height) * 2.4) {
    return null;
  }
  // Mean distance from both outlines, relative to the size of the box.
  // Weighted by length, as a slow pen leaves more samples.
  var round = 0.0, square = 0.0;
  for (var i = 1; i < points.length; i++) {
    final weight = (points[i] - points[i - 1]).distance / length;
    final v = Offset.lerp(points[i - 1], points[i], .5)! - box.center;
    final x = (v.dx / (box.width / 2)).abs();
    final y = (v.dy / (box.height / 2)).abs();
    round += (math.sqrt(x * x + y * y) - 1).abs() * weight;
    square += (math.max(x, y) - 1).abs() * weight;
  }
  if (math.min(round, square) > .08) return null;
  return (
    shape: round < square ? InkShape.ellipse : InkShape.rectangle,
    start: box.topLeft,
    end: box.bottomRight,
  );
}
