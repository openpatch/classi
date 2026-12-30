import 'package:material_ui/material_ui.dart';

import 'ink.dart';

/// Strokes and images selected on one page. Items are compared by identity,
/// so a selection silently empties when undo replaces its items.
class InkSelection extends ChangeNotifier {
  int? _page;
  Set<InkItem> _items = const {};

  int? get page => _page;

  /// The selected items that still exist on [page], bottom to top.
  List<InkItem> on(InkDocument document, int page) => page != _page
      ? const []
      : [
          for (final item in document.items(page))
            if (_items.contains(item)) item,
        ];

  void select(int page, Iterable<InkItem> items) {
    _page = page;
    _items = Set.identity()..addAll(items);
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty && _page == null) return;
    _page = null;
    _items = const {};
    notifyListeners();
  }
}

Rect? boundsOf(Iterable<InkItem> items) {
  Rect? result;
  for (final item in items) {
    result = result?.expandToInclude(item.bounds) ?? item.bounds;
  }
  return result;
}

/// Lasso and vertical-space guides of a gesture in progress, in page units.
class SelectionGuides extends ChangeNotifier {
  List<Offset> _lasso = const [];
  List<Offset> get lasso => _lasso;
  ({double from, double to})? _space;
  ({double from, double to})? get space => _space;

  set lasso(List<Offset> points) {
    _lasso = points;
    notifyListeners();
  }

  set space(({double from, double to})? value) {
    _space = value;
    notifyListeners();
  }

  void clear() {
    _lasso = const [];
    _space = null;
    notifyListeners();
  }
}

/// Radius of the resize handle in logical pixels.
const selectionHandle = 11.0;

class SelectionPainter extends CustomPainter {
  SelectionPainter({
    required this.document,
    required this.page,
    required this.selection,
    required this.guides,
    required this.color,
  }) : super(
         repaint: Listenable.merge([
           selection,
           guides,
           document.pageChanges(page),
         ]),
       );

  final InkDocument document;
  final int page;
  final InkSelection selection;
  final SelectionGuides guides;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / pageWidth;
    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final fill = Paint()..color = color.withValues(alpha: .08);

    final bounds = boundsOf(selection.on(document, page));
    if (bounds != null) {
      final rect = Rect.fromPoints(
        bounds.topLeft * scale,
        bounds.bottomRight * scale,
      ).inflate(4);
      canvas
        ..drawRect(rect, fill)
        ..drawRect(rect, outline)
        ..drawCircle(rect.bottomRight, selectionHandle, Paint()..color = color)
        ..drawCircle(
          rect.bottomRight,
          selectionHandle - 3,
          Paint()..color = Colors.white,
        );
    }

    final lasso = guides.lasso;
    if (lasso.length > 1) {
      final path = Path()..addPolygon([for (final p in lasso) p * scale], true);
      canvas
        ..drawPath(path, fill)
        ..drawPath(path, outline);
    }

    if (guides.space case (:final from, :final to)) {
      final a = from * scale;
      final b = to * scale;
      canvas.drawRect(
        Rect.fromLTRB(0, a < b ? a : b, size.width, a < b ? b : a),
        fill,
      );
      for (final y in [a, b]) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), outline);
      }
    }
  }

  @override
  bool shouldRepaint(SelectionPainter old) =>
      old.document != document ||
      old.page != page ||
      old.selection != selection ||
      old.guides != guides ||
      old.color != color;
}
