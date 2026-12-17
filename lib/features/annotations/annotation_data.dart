import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'board.dart';
import 'ink.dart';

/// Stored in the encrypted library alongside a reference to immutable media.
/// Boards are numbered after the source pages, keeping page numbers stable.
/// [order] lists the shown stable numbers in display order after pages were
/// inserted, moved or removed; null shows every page in numbering order.
class AnnotationData {
  const AnnotationData({
    required this.pages,
    required this.boards,
    this.companions = const {},
    this.order,
  });

  final Map<int, List<InkItem>> pages;
  final List<BoardTemplate> boards;
  final Map<int, int> companions;
  final List<int>? order;

  /// Throws unless [raw] lists distinct page numbers. Whether they exist is
  /// checked once the page count is known.
  static List<int>? readOrder(Object? raw) {
    if (raw == null) return null;
    final order = (raw as List).cast<int>().toList();
    final seen = <int>{};
    if (order.isEmpty || order.any((id) => id < 1 || !seen.add(id))) {
      throw const FormatException('Invalid page order');
    }
    return List.unmodifiable(order);
  }

  /// Null when [order] shows all [total] pages in numbering order.
  static List<int>? normalizeOrder(List<int> order, int total) =>
      PageLayout(order: order).isIdentity(total)
      ? null
      : List.unmodifiable(order);

  static Map<int, int> readCompanions(Map<String, dynamic> data) {
    final result = <int, int>{};
    final used = <int>{};
    for (final pair in (data['companions'] as List? ?? const [])) {
      if (pair case [
        int page,
        int board,
      ] when page > 0 && board > page && used.add(page) && used.add(board)) {
        result[page] = board;
      } else {
        throw const FormatException('Invalid board pairing');
      }
    }
    return result;
  }

  static List<List<int>> writeCompanions(Map<int, int> pairs) => [
    for (final pair in pairs.entries) [pair.key, pair.value],
  ];

  // Older versions would ignore the order and drop it on their next save.
  Map<String, Object> toJson() => {
    'version': order == null ? 1 : 2,
    'order': ?order,
    if (companions.isNotEmpty) 'companions': writeCompanions(companions),
    'boards': [for (final board in boards) board.name],
    'pages': {
      for (final entry in pages.entries)
        if (entry.value.isNotEmpty)
          entry.key.toString(): [
            for (final stroke in entry.value) stroke.toJson(),
          ],
    },
  };

  factory AnnotationData.fromJson(Map<String, dynamic> json) {
    if (json['version'] != 1 && json['version'] != 2) {
      throw const FormatException('Unknown ink version');
    }
    final pages = <int, List<InkItem>>{};
    final rawPages = json['pages'] as Map<String, dynamic>;
    for (final entry in rawPages.entries) {
      final number = int.parse(entry.key);
      if (number < 1) throw const FormatException('Invalid page');
      final strokes = <InkItem>[];
      for (final item in (entry.value as List).cast<Map<String, dynamic>>()) {
        strokes.add(InkItem.fromJson(item));
      }
      pages[number] = strokes;
    }
    return AnnotationData(
      pages: pages,
      companions: readCompanions(json),
      order: readOrder(json['order']),
      boards: [
        for (final name in (json['boards'] as List).cast<String>())
          BoardTemplate.values.byName(name),
      ],
    );
  }

  static Future<AnnotationData> decode(String value) => compute(_decode, value);
  static AnnotationData _decode(String value) =>
      AnnotationData.fromJson(jsonDecode(value) as Map<String, dynamic>);

  Future<String> encode() async {
    var count = 0;
    for (final strokes in pages.values) {
      for (final stroke in strokes) {
        if (stroke is PlacedImage) return compute(_encode, this);
        count += (stroke as InkStroke).points.length;
        if (count > 1000) return compute(_encode, this);
      }
    }
    return _encode(this);
  }

  static String _encode(AnnotationData value) => jsonEncode(value.toJson());
}
