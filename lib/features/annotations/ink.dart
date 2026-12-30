import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'ink_shapes.dart';

enum InkTool { navigate, pen, highlighter, eraser, select, space, shape, laser }

/// Window transfers from before the select tool named it images.
InkTool inkToolByName(String name) =>
    name == 'images' ? InkTool.select : InkTool.values.byName(name);

/// Like rnote: either cut away only the touched parts or remove whole strokes.
enum EraserMode { split, stroke }

/// Eraser radius in page units for the selected line width.
double eraserRadius(double width) => 6 + width * 2.5;

/// Both axes use the same units to preserve angles and round pen tips.
const pageWidth = 1000.0;

sealed class InkItem {
  const InkItem();
  Map<String, Object> toJson();

  /// The painted area in page units.
  Rect get bounds;

  InkItem moved(Offset delta);

  /// Scales around [origin], including pen widths.
  InkItem scaled(Offset origin, double factor);

  /// Whether a tap at [point] within [radius] page units touches this item.
  bool hits(Offset point, double radius);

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
  @override
  final Rect bounds;

  @override
  PlacedImage moved(Offset delta) => PlacedImage(png, bounds.shift(delta));

  @override
  PlacedImage scaled(Offset origin, double factor) => PlacedImage(
    png,
    Rect.fromPoints(
      origin + (bounds.topLeft - origin) * factor,
      origin + (bounds.bottomRight - origin) * factor,
    ),
  );

  @override
  bool hits(Offset point, double radius) =>
      bounds.inflate(radius).contains(point);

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

  InkStroke._piece(
    this.points,
    this.pressures,
    this.color,
    this.width, {
    required this.smooth,
    required this.taper,
  });

  final bool smooth;
  final bool taper;
  final List<double>? pressures;

  // Completed strokes never change, so their bounds and painted geometry are
  // computed once. Appending to the active stroke invalidates both.
  Rect? _bounds;
  _Geometry? _geometry;

  @override
  Rect get bounds => _bounds ??= () {
    var left = points.first.dx, right = left;
    var top = points.first.dy, bottom = top;
    for (final p in points) {
      if (p.dx < left) left = p.dx;
      if (p.dx > right) right = p.dx;
      if (p.dy < top) top = p.dy;
      if (p.dy > bottom) bottom = p.dy;
    }
    return Rect.fromLTRB(left, top, right, bottom).inflate(width / 2);
  }();

  void append(Offset point, double? pressure) {
    _bounds = null;
    _geometry = null;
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

  // Moving keeps the cached outline, so dragging a selection stays cheap.
  @override
  InkStroke moved(Offset delta) {
    final geometry = _geometry;
    return InkStroke._piece(
        [for (final p in points) p + delta],
        pressures,
        color,
        width,
        smooth: smooth,
        taper: taper,
      )
      .._bounds = _bounds?.shift(delta)
      .._geometry = geometry == null
          ? null
          : (
              fill: geometry.fill?.shift(delta),
              line: geometry.line?.shift(delta),
            );
  }

  @override
  InkStroke scaled(Offset origin, double factor) => InkStroke._piece(
    [for (final p in points) origin + (p - origin) * factor],
    pressures,
    color,
    width * factor,
    smooth: smooth,
    taper: taper,
  );

  /// The same outline in another color.
  InkStroke recolored(Color next) =>
      InkStroke._piece(
          points,
          pressures,
          next,
          width,
          smooth: smooth,
          taper: taper,
        )
        .._bounds = _bounds
        .._geometry = _geometry;

  @override
  bool hits(Offset point, double radius) {
    final tolerance = radius + width / 2;
    if (!bounds.inflate(radius).contains(point)) return false;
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

  /// The parts of this stroke outside an eraser circle, or null when the
  /// circle does not touch it. Cut ends stay round and tangent to the circle.
  List<InkStroke>? erase(Offset center, double radius) {
    final r = radius + width / 2;
    if (!bounds.inflate(radius).contains(center)) return null;
    final r2 = r * r;
    bool inside(Offset p) => (p - center).distanceSquared < r2;
    if (points.length == 1) return inside(points.first) ? const [] : null;

    final samples = pressures;
    final pieces = <InkStroke>[];
    var hit = false;
    List<Offset>? piecePoints;
    List<double>? piecePressures;
    var fromStart = false;

    void open(Offset p, double? pressure, {bool start = false}) {
      piecePoints = [p];
      piecePressures = samples == null ? null : [pressure!];
      fromStart = start;
    }

    void close() {
      final current = piecePoints;
      piecePoints = null;
      if (current == null || current.length < 2) return;
      var length = 0.0;
      for (var i = 1; i < current.length && length < .5; i++) {
        length += (current[i] - current[i - 1]).distance;
      }
      if (length < .5) return;
      pieces.add(
        InkStroke._piece(
          current,
          piecePressures,
          color,
          width,
          smooth: smooth,
          // Only the original beginning tapers. Cut ends keep full width.
          taper: taper && fromStart,
        ),
      );
    }

    if (inside(points.first)) {
      hit = true;
    } else {
      open(points.first, samples?.first, start: true);
    }
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];
      final d = b - a;
      final f = a - center;
      final dd = d.distanceSquared;
      double? pressureAt(double t) => samples == null
          ? null
          : samples[i - 1] + (samples[i] - samples[i - 1]) * t;
      var enter = 1.0, exit = 0.0;
      if (dd > 0) {
        final bq = f.dx * d.dx + f.dy * d.dy;
        final disc = bq * bq - dd * (f.distanceSquared - r2);
        if (disc > 0) {
          final root = math.sqrt(disc);
          enter = math.max(0.0, (-bq - root) / dd);
          exit = math.min(1.0, (-bq + root) / dd);
        }
      } else if (inside(b)) {
        enter = 0;
        exit = 1;
      }
      if (enter >= exit) {
        // The segment stays outside the eraser.
        piecePoints?.add(b);
        piecePressures?.add(samples![i]);
        continue;
      }
      hit = true;
      if (enter > 0) {
        piecePoints?.add(a + d * enter);
        piecePressures?.add(pressureAt(enter)!);
      }
      close();
      if (exit < 1) {
        open(a + d * exit, pressureAt(exit));
        piecePoints!.add(b);
        piecePressures?.add(samples![i]);
      }
    }
    close();
    return hit ? pieces : null;
  }
}

/// Which pages are shown, in which order, and which pairs sit side by side
/// in two columns. Pages are stable ids: source pages first, then boards in
/// the order they were added. Removing a page only hides its id.
class PageLayout {
  const PageLayout({required this.order, this.companions = const {}});

  final List<int> order;
  final Map<int, int> companions;

  bool isIdentity(int total) {
    if (order.length != total) return false;
    for (var i = 0; i < order.length; i++) {
      if (order[i] != i + 1) return false;
    }
    return true;
  }

  PageLayout copyWith({List<int>? order, Map<int, int>? companions}) =>
      PageLayout(
        order: List.unmodifiable(order ?? this.order),
        companions: Map.unmodifiable(companions ?? this.companions),
      );

  Map<String, Object> toJson() => {
    'order': order,
    'companions': [
      for (final pair in companions.entries) [pair.key, pair.value],
    ],
  };

  factory PageLayout.fromJson(Map<String, dynamic> json) => PageLayout(
    order: List.unmodifiable((json['order'] as List).cast<int>()),
    companions: Map.unmodifiable({
      for (final pair in (json['companions'] as List).cast<List>())
        pair[0] as int: pair[1] as int,
    }),
  );
}

/// An ink edit of one page, or with [page] 0 a change of the page layout.
typedef _Edit = ({
  int page,
  List<InkItem> before,
  List<InkItem> after,
  PageLayout? from,
  PageLayout? to,
});

_Edit _inkEdit(int page, List<InkItem> before, List<InkItem> after) =>
    (page: page, before: before, after: after, from: null, to: null);

class InkDocument extends ChangeNotifier {
  // Pointer moves only repaint the ink. Toolbars and back navigation listen
  // to the document itself for gesture boundaries and history changes.
  final _motion = ValueNotifier<int>(0);
  Listenable get motion => _motion;

  // Fires only when the committed content of one page changes, so other
  // pages and the toolbar do not repaint while a page is being erased.
  final _pageSignals = <int, _Signal>{};
  Listenable pageChanges(int page) =>
      _pageSignals.putIfAbsent(page, _Signal.new);
  void _pageChanged(int page) => _pageSignals[page]?.ping();
  InkStroke? active(int page) => page == _page ? _active : null;
  Iterable<InkStroke> committed(int page) =>
      (page == _page && _active != null
              ? _before
              : _pages[page] ?? const <InkItem>[])
          .whereType<InkStroke>();

  @override
  void dispose() {
    _motion.dispose();
    for (final signal in _pageSignals.values) {
      signal.dispose();
    }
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
        if (edit.from case final from?)
          [0, from.toJson(), edit.to!.toJson()]
        else
          [edit.page, refs(edit.before), refs(edit.after)],
    ];
    final images = <Uint8List, int>{};
    return {
      'pages': {
        for (final page in _pages.entries) '${page.key}': refs(page.value),
      },
      'layout': ?_layout?.toJson(),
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
        if (edit[0] == 0)
          (
            page: 0,
            before: const <InkItem>[],
            after: const <InkItem>[],
            from: PageLayout.fromJson(edit[1] as Map<String, dynamic>),
            to: PageLayout.fromJson(edit[2] as Map<String, dynamic>),
          )
        else
          _inkEdit(
            edit[0] as int,
            resolve(edit[1] as List),
            resolve(edit[2] as List),
          ),
    ];
    final pages = state['pages'] as Map<String, dynamic>;
    return InkDocument({
        for (final page in pages.entries)
          int.parse(page.key): resolve(page.value as List),
      })
      .._layout = switch (state['layout']) {
        final Map<String, dynamic> json => PageLayout.fromJson(json),
        _ => null,
      }
      .._undo.addAll(history('undo'))
      .._redo.addAll(history('redo'));
  }

  final Map<int, List<InkItem>> _pages;

  // Null until the editor knows how many pages there are.
  PageLayout? _layout;
  PageLayout? get layout => _layout;

  /// Sets the layout without an undo step, e.g. when restoring.
  void initLayout(PageLayout layout) {
    _layout = layout;
    notifyListeners();
  }

  /// Changes the visible pages as one undoable edit.
  void changeLayout(PageLayout next) {
    final before = _layout;
    if (drawing || before == null) return;
    _layout = next;
    _record((
      page: 0,
      before: const [],
      after: const [],
      from: before,
      to: next,
    ));
    notifyListeners();
  }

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
  bool _modified = false;
  double _eraser = 10;
  EraserMode _eraserMode = EraserMode.split;
  // The shape following the pointer, or null for freehand strokes.
  InkShape? _shape;
  Offset _shapeStart = Offset.zero;
  // The freehand stroke that [straighten] replaced.
  InkStroke? _freehand;

  List<InkItem> _items(int page) => _pages[page] ?? const [];

  /// All items of a page, bottom to top.
  List<InkItem> items(int page) => _items(page);

  /// Replaces the items of a page as one undoable edit.
  void replace(int page, List<InkItem> after) {
    if (drawing) return;
    final before = _items(page);
    _pages[page] = after;
    _record(_inkEdit(page, before, after));
    _pageChanged(page);
    notifyListeners();
  }

  /// Starts a gesture that rewrites the items of [page], such as moving a
  /// selection. [finish] records all [rewrite] calls as one edit.
  void beginRewrite(int page) {
    if (drawing) return;
    _page = page;
    _before = _items(page);
    _pages[page] = [..._before];
    _modified = false;
    notifyListeners();
  }

  void rewrite(List<InkItem> items) {
    final page = _page;
    if (page == null || _active != null) return;
    _pages[page] = items;
    _modified = true;
    _pageChanged(page);
  }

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
    _record(_inkEdit(page, before, after));
    _pageChanged(page);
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
    EraserMode eraserMode = EraserMode.split,
    double? eraser,
    InkShape shape = InkShape.line,
  }) {
    if (drawing ||
        tool == InkTool.navigate ||
        tool == InkTool.select ||
        tool == InkTool.space ||
        tool == InkTool.laser) {
      return;
    }
    _page = page;
    _before = _items(page);
    _pages[page] = [..._before];
    _last = point;
    _modified = false;
    if (tool == InkTool.eraser) {
      _eraser = eraser ?? eraserRadius(width);
      _eraserMode = eraserMode;
      if (_erase(point)) _pageChanged(page);
    } else {
      _modified = true;
      final marker = tool == InkTool.highlighter;
      final freehand = tool != InkTool.shape;
      if (!freehand) {
        _shape = shape;
        _shapeStart = point;
      }
      _active = InkStroke(
        point,
        marker ? color.withValues(alpha: .32) : color,
        marker ? width * 6 : width,
        smooth: freehand && !marker,
        taper: freehand && !marker,
        pressure: freehand && !marker ? pressure : null,
      );
      _pages[page]!.add(_active!);
    }
    notifyListeners();
  }

  /// The eraser radius of the current or last gesture, in page units.
  double get eraserSize => _eraser;

  /// Grows the eraser of the current gesture, e.g. as a hand presses flat.
  void resizeEraser(double radius) {
    if (drawing && _active == null && radius > _eraser) _eraser = radius;
  }

  bool _erase(Offset point) {
    final items = _pages[_page]!;
    var changed = false;
    for (var i = items.length - 1; i >= 0; i--) {
      final item = items[i];
      if (item is! InkStroke) continue;
      final pieces = item.erase(point, _eraser);
      if (pieces == null) continue;
      if (_eraserMode == EraserMode.stroke) {
        items.removeAt(i);
      } else {
        items.replaceRange(i, i + 1, pieces);
      }
      changed = true;
    }
    _modified |= changed;
    return changed;
  }

  /// Turns the freehand stroke being drawn into the line, rectangle or
  /// ellipse it resembles. A line keeps following the pointer. The first undo
  /// afterwards brings the freehand stroke back.
  bool straighten() {
    final active = _active;
    if (active == null || _shape != null || _freehand != null) return false;
    final match = recognizeShape(active.points);
    if (match == null) return false;
    _freehand = active;
    _reshape(match.shape, match.start, match.end);
    if (match.shape == InkShape.line) {
      _shape = match.shape;
      _shapeStart = match.start;
    }
    _motion.value++;
    return true;
  }

  void _reshape(InkShape shape, Offset start, Offset end) {
    final active = _active!;
    _active = InkStroke._piece(
      shapePoints(shape, start, end, active.width),
      null,
      active.color,
      active.width,
      smooth: false,
      taper: false,
    );
    _pages[_page]!.last = _active!;
  }

  void move(Offset point, {double? pressure}) {
    if (!drawing || _last == point) return;
    if (_shape case final shape?) {
      _reshape(shape, _shapeStart, point);
    } else if (_freehand != null) {
      // A closed shape stays as it was recognized.
    } else if (_active != null) {
      _active!.append(point, pressure);
    } else {
      // Sample between pointer events densely enough that the circles of
      // a quick sweep leave no slivers behind.
      final step = math.max(1.0, _eraser / 4);
      final steps = math.max(1, ((point - _last!).distance / step).ceil());
      var changed = false;
      for (var i = 1; i <= steps; i++) {
        changed |= _erase(Offset.lerp(_last, point, i / steps)!);
      }
      if (changed) _pageChanged(_page!);
    }
    _last = point;
    if (_active != null) _motion.value++;
  }

  void finish({bool cancel = false}) {
    final page = _page;
    if (page == null) return;
    final after = _items(page);
    final freehand = _freehand;
    // A tap with the shape tool leaves nothing behind.
    if (_shape != null && _active!.bounds.longestSide < _active!.width + 4) {
      cancel = true;
    }
    if (cancel || !_modified) {
      _pages[page] = _before;
    } else if (freehand != null) {
      final drawn = [..._before, freehand];
      _record(_inkEdit(page, _before, drawn));
      _record(_inkEdit(page, drawn, after));
    } else {
      _record(_inkEdit(page, _before, after));
    }
    final changed = _modified;
    _active = null;
    _shape = null;
    _freehand = null;
    _page = null;
    _before = const [];
    _modified = false;
    if (changed) _pageChanged(page);
    notifyListeners();
  }

  void undo() {
    if (!canUndo) return;
    _revision++;
    final edit = _undo.removeLast();
    _redo.add(edit);
    if (edit.from case final from?) {
      _layout = from;
    } else {
      _pages[edit.page] = edit.before;
      _pageChanged(edit.page);
    }
    notifyListeners();
  }

  void redo() {
    if (!canRedo) return;
    _revision++;
    final edit = _redo.removeLast();
    _undo.add(edit);
    if (edit.to case final to?) {
      _layout = to;
    } else {
      _pages[edit.page] = edit.after;
      _pageChanged(edit.page);
    }
    notifyListeners();
  }
}

class _Signal extends ChangeNotifier {
  void ping() => notifyListeners();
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
    } else {
      final geometry = stroke._geometry ??= stroke.smooth
          ? _buildPen(stroke)
          : (fill: null, line: Path()..addPolygon(stroke.points, false));
      if (geometry.fill case final fill?) canvas.drawPath(fill, paint);
      if (geometry.line case final line?) {
        canvas.drawPath(line, paint..style = PaintingStyle.stroke);
      }
    }
  }
  canvas.restore();
}

typedef _Geometry = ({Path? fill, Path? line});

double _radius(InkStroke stroke, int i) =>
    stroke.width * .5 * (.35 + .65 * math.sqrt(stroke.pressures?[i] ?? 1));

_Geometry _buildPen(InkStroke stroke) {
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
  final variableWidth = stroke.taper || stroke.pressures != null;
  if (variableWidth && body == null) {
    ribbon.addOval(Rect.fromCircle(center: last, radius: scaled(radius)));
  }
  return (fill: variableWidth ? ribbon : null, line: body);
}
