import 'dart:ui';

import 'package:classi/features/annotations/annotation_data.dart';
import 'package:classi/features/annotations/board.dart';
import 'package:classi/features/annotations/page_columns.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const portrait = Size(600, 800);
  const board = Size(800, 450);

  test(
    'consecutive pages share a row with an unpaired final page on the left',
    () {
      final layout = twoColumnLayout([portrait, portrait, portrait], 8, {});
      expect(layout.documentSize, const Size(1224, 1624));
      final pages = layout.pageLayouts;
      expect(pages[0], const Rect.fromLTWH(8, 8, 600, 800));
      expect(pages[1], const Rect.fromLTWH(616, 8, 600, 800));
      expect(pages[2], const Rect.fromLTWH(8, 816, 600, 800));
      final firstRow = columnRow(pages, 2);
      expect(firstRow, columnRow(pages, 1));
      expect(columnRow(pages, 3).size, firstRow.size);
      expect(columnPage(firstRow, pages, 2), 2);
      expect(columnPage(pages[0], pages, 2), 1);
      expect(columnPage(pages[2], pages, 1), 3);
    },
  );

  test(
    'a saved companion board follows its worksheet without renumbering pages',
    () async {
      const data = AnnotationData(
        pages: {},
        boards: [BoardTemplate.squared],
        companions: {2: 5},
      );
      final restored = await AnnotationData.decode(await data.encode());
      expect(restored.companions, {2: 5});
      final pages = twoColumnLayout(
        [portrait, portrait, portrait, portrait, board],
        8,
        restored.companions,
      ).pageLayouts;
      expect(pages[4].size, board);
      expect(pages[4].topLeft, pages[1].topRight + const Offset(8, 0));
      expect(pages[2].top, pages[1].bottom + 8);
      expect(pages[3].top, pages[2].top);
      final row = columnRow(pages, 2);
      expect(columnPage(row, pages, 5), 5);
      expect(columnPage(row.shift(const Offset(0, 120)), pages, 5), 5);
      expect(columnPage(row.shift(const Offset(0, 600)), pages, 5), 3);
      expect(columnPage(row, pages, 1), 2);
      expect(columnPage(row, pages, 2), 2);
    },
  );

  test(
    'older drawings default to consecutive pages and duplicate pairs are rejected',
    () {
      final data = const AnnotationData(pages: {}, boards: []).toJson();
      expect(AnnotationData.fromJson(data).companions, isEmpty);
      data['companions'] = [
        [1, 3],
        [2, 3],
      ];
      expect(() => AnnotationData.fromJson(data), throwsFormatException);
    },
  );
}
