import 'dart:math' as math;
import 'dart:ui';

import 'package:pdfrx/pdfrx.dart';

/// Keep the layout indexed by original page number, even when a board
/// appended at the end of the document is shown beside an earlier page.
PdfPageLayout twoColumnLayout(
  List<Size> sizes,
  double margin,
  Map<int, int> companions,
) {
  final rects = List<Rect>.filled(sizes.length, Rect.zero);
  final rightPages = companions.values.toSet();
  final order = [
    for (var page = 1; page <= sizes.length; page++)
      if (!rightPages.contains(page)) page,
  ];
  final rows = <(int, int?)>[];
  var width = 0.0;
  for (var i = 0; i < order.length; i++) {
    final left = order[i];
    int? right = companions[left];
    if (right == null &&
        i + 1 < order.length &&
        !companions.containsKey(order[i + 1])) {
      right = order[++i];
    }
    rows.add((left, right));
    final rowWidth =
        sizes[left - 1].width + margin + sizes[(right ?? left) - 1].width;
    width = math.max(width, rowWidth);
  }

  var top = margin;
  for (final (left, right) in rows) {
    final a = sizes[left - 1];
    final b = right == null ? null : sizes[right - 1];
    final x = margin + (width - a.width - margin - (b?.width ?? a.width)) / 2;
    rects[left - 1] = Offset(x, top) & a;
    if (right != null && b != null) {
      rects[right - 1] = Offset(x + a.width + margin, top) & b;
    }
    top += math.max(a.height, b?.height ?? 0) + margin;
  }
  return PdfPageLayout(
    pageLayouts: rects,
    documentSize: Size(width + 2 * margin, top),
  );
}

/// Prefer the last page touched in the central row. This also targets
/// clipboard pastes when both pages are fully visible.
int columnPage(Rect viewport, List<Rect> pages, int preferred) {
  var best = 1;
  var distance = double.infinity;
  for (final (index, rect) in pages.indexed) {
    if (!viewport.overlaps(rect)) continue;
    final dy =
        (viewport.center.dy - viewport.center.dy.clamp(rect.top, rect.bottom))
            .abs();
    if (dy < distance) {
      best = index + 1;
      distance = dy;
    }
  }
  // A shorter landscape board may end above the viewport center even
  // though its worksheet occupies the central row.
  if (preferred > 0 && preferred <= pages.length) {
    final touched = pages[preferred - 1];
    if (touched.top == pages[best - 1].top && viewport.overlaps(touched)) {
      return preferred;
    }
  }
  return best;
}

Rect columnRow(List<Rect> pages, int page, {double margin = 8}) {
  final target = pages[page - 1];
  final row = pages
      .where((r) => r.top == target.top)
      .fold(target, (a, b) => a.expandToInclude(b));
  // Reserve the empty right column for an odd last page, keeping the
  // same scale as adjacent pairs when switching layouts.
  if (row == target) {
    return Rect.fromLTRB(
      target.left,
      target.top,
      target.right + margin + target.width,
      target.bottom,
    );
  }
  return row;
}
