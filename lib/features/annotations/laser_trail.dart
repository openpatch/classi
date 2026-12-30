import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

const laserColor = Color(0xffff1744);

/// A trail that follows the pointer and fades by itself. It never becomes
/// part of the drawing.
class LaserTrail extends ChangeNotifier {
  LaserTrail(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  static const _life = Duration(milliseconds: 1200);

  late final Ticker _ticker;
  Duration _now = Duration.zero;
  final _points = <({Offset at, Duration time, bool start})>[];
  bool get isEmpty => _points.isEmpty;

  void add(Offset point, {bool start = false}) {
    if (!_ticker.isActive) {
      _now = Duration.zero;
      _ticker.start();
    }
    _points.add((at: point, time: _now, start: start));
    notifyListeners();
  }

  void clear() {
    _points.clear();
    _ticker.stop();
    notifyListeners();
  }

  void _tick(Duration elapsed) {
    _now = elapsed;
    _points.removeWhere((p) => elapsed - p.time >= _life);
    if (_points.isEmpty) _ticker.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

class LaserPainter extends CustomPainter {
  LaserPainter(this.trail) : super(repaint: trail);
  final LaserTrail trail;

  @override
  void paint(Canvas canvas, Size size) {
    final points = trail._points;
    // The trail thins out instead of turning transparent: overlapping
    // translucent segments would show a dot at every sample.
    final paint = Paint()
      ..color = laserColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final (i, point) in points.indexed) {
      final age = trail._now - point.time;
      final left = 1 - age.inMicroseconds / LaserTrail._life.inMicroseconds;
      if (left <= 0) continue;
      paint.strokeWidth = 6 * left;
      // Curves between the middles of neighboring samples round the corners.
      final from = point.start || i == 0
          ? point.at
          : Offset.lerp(points[i - 1].at, point.at, .5)!;
      final last = i == points.length - 1 || points[i + 1].start;
      final to = last ? point.at : Offset.lerp(point.at, points[i + 1].at, .5)!;
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..quadraticBezierTo(point.at.dx, point.at.dy, to.dx, to.dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(LaserPainter old) => old.trail != trail;
}
