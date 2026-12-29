import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:path/path.dart' as p;

import '../../core/database/app_database.dart';

/// Folder inside the material folder that receives the exported reviews.
const reviewExportFolder = 'nachbereitung';

/// The reviews as JSON, one file name per group.
///
/// Meant for tools that work on the material, so it holds what belongs to the
/// lesson: day, topic, material and review. Lesson descriptions, notes,
/// grades and everything about students stay in the library.
Future<Map<String, String>> buildReviewExports(AppDatabase db) async {
  final reviews = await db.select(db.lessonReviewsTable).get();
  if (reviews.isEmpty) return const {};
  final groups = {
    for (final group in await db.select(db.groupsTable).get()) group.id: group,
  };
  final years = {
    for (final year in await db.select(db.schoolYearsTable).get())
      year.id: year.label,
  };
  final sessions = await db.select(db.sessionsTable).get();
  final attachments = await (db.select(
    db.attachmentsTable,
  )..where((t) => t.sourcePath.isNotNull() & t.studentId.isNull())).get();
  final resources = await db.select(db.lessonResourcesTable).get();

  final byGroup = <int, List<LessonReview>>{};
  for (final review in reviews) {
    byGroup.putIfAbsent(review.groupId, () => []).add(review);
  }

  final files = <String, String>{};
  for (final MapEntry(key: groupId, value: groupReviews) in byGroup.entries) {
    final group = groups[groupId];
    if (group == null) continue;
    groupReviews.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.periodStart.compareTo(b.periodStart);
    });
    final year = years[group.schoolYearId];
    var name = _slug([?year, group.name].join('-'));
    if (files.containsKey('$name.json')) name = '$name-$groupId';
    files['$name.json'] =
        '${const JsonEncoder.withIndent('  ').convert({
          'format': 1,
          'group': group.name,
          'schoolYear': year,
          'lessons': [for (final review in groupReviews) _lesson(review, sessions.where((s) => s.groupId == groupId && s.date == review.date && s.periodStart == review.periodStart), attachments.where((a) => a.groupId == groupId && a.lessonDate == review.date), resources.where((r) => r.groupId == groupId && r.lessonDate == review.date))],
        })}\n';
  }
  return files;
}

Map<String, Object?> _lesson(
  LessonReview review,
  Iterable<Session> sessions,
  Iterable<Attachment> attachments,
  Iterable<LessonResource> resources,
) {
  final date = review.date;
  final topics = {
    for (final session in sessions)
      if (session.label.trim().isNotEmpty) session.label.trim(),
  };
  final end = sessions.isEmpty ? review.periodStart : sessions.first.periodEnd;
  final seen = <String>{};
  return {
    'date':
        '${date.year}-${'${date.month}'.padLeft(2, '0')}-'
        '${'${date.day}'.padLeft(2, '0')}',
    'periods': review.periodStart == 0
        ? null
        : [
            review.periodStart,
            end < review.periodStart ? review.periodStart : end,
          ],
    'topic': topics.isEmpty ? null : topics.join(' / '),
    'cancelled': review.cancelled,
    'rating': review.rating,
    'progress': review.progress,
    'continueAt': review.continueAt,
    'issue': review.issue,
    'issueSource': review.issueSource,
    'nextTime': review.nextTime,
    'material': [
      for (final attachment in attachments)
        if (seen.add('${attachment.sourcePath}@${attachment.sourceCommit}'))
          {'path': attachment.sourcePath, 'commit': attachment.sourceCommit},
    ],
    'resources': [
      for (final resource in resources)
        {'title': resource.title, 'url': resource.url},
    ],
  };
}

/// Writes the exports into [materialRoot]. Files whose content did not change
/// are left untouched. Returns how many were written.
Future<int> writeReviewExports(AppDatabase db, String materialRoot) async {
  final exports = await buildReviewExports(db);
  if (exports.isEmpty) return 0;
  // A folder that is gone (unmounted, renamed) must not be created anew.
  if (!await Directory(materialRoot).exists()) {
    throw FileSystemException('Material folder not found', materialRoot);
  }
  final folder = Directory(p.join(materialRoot, reviewExportFolder));
  await folder.create();
  var written = 0;
  for (final MapEntry(key: name, value: content) in exports.entries) {
    final file = File(p.join(folder.path, name));
    if (await file.exists() && await file.readAsString() == content) continue;
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(content, flush: true);
    await temp.rename(file.path);
    written++;
  }
  return written;
}

String _slug(String value) => value
    .toLowerCase()
    .replaceAll('ä', 'ae')
    .replaceAll('ö', 'oe')
    .replaceAll('ü', 'ue')
    .replaceAll('ß', 'ss')
    .replaceAll(RegExp('[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');
