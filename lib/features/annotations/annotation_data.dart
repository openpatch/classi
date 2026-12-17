import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'board.dart';
import 'ink.dart';

/// Stored in the encrypted library alongside a reference to immutable media.
/// Appended boards follow the source pages, keeping page numbers stable.
class AnnotationData {
  const AnnotationData({
    required this.pages,
    required this.boards,
    this.companions = const {},
  });

  final Map<int, List<InkItem>> pages;
  final List<BoardTemplate> boards;
  final Map<int, int> companions;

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

  Map<String, Object> toJson() => {
    'version': 1,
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
    if (json['version'] != 1) {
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
