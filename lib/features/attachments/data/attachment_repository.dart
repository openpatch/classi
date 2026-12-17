import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

/// Where an attachment belongs. Exactly one of the scopes lists it:
/// a group's files include its lesson files, a student's files are their own.
sealed class AttachmentScope {
  const AttachmentScope();
}

/// Files of the library that belong to no group or student.
class GeneralAttachments extends AttachmentScope {
  const GeneralAttachments();

  @override
  bool operator ==(Object other) => other is GeneralAttachments;

  @override
  int get hashCode => 0;
}

/// Files of a group, including those tied to one of its lesson days.
class GroupAttachments extends AttachmentScope {
  const GroupAttachments(this.groupId);

  final int groupId;

  @override
  bool operator ==(Object other) =>
      other is GroupAttachments && other.groupId == groupId;

  @override
  int get hashCode => Object.hash('group', groupId);
}

/// Files of a group tied to the lessons on [date].
class LessonAttachments extends AttachmentScope {
  LessonAttachments(this.groupId, DateTime date)
    : date = DateTime(date.year, date.month, date.day);

  final int groupId;
  final DateTime date;

  @override
  bool operator ==(Object other) =>
      other is LessonAttachments &&
      other.groupId == groupId &&
      other.date == date;

  @override
  int get hashCode => Object.hash('lesson', groupId, date);
}

/// Files of one student.
class StudentAttachments extends AttachmentScope {
  const StudentAttachments(this.studentId);

  final int studentId;

  @override
  bool operator ==(Object other) =>
      other is StudentAttachments && other.studentId == studentId;

  @override
  int get hashCode => Object.hash('student', studentId);
}

/// The tags of [attachment], in the order they were entered.
List<String> attachmentTags(Attachment attachment) =>
    decodeAttachmentTags(attachment.tagsJson);

List<String> decodeAttachmentTags(String json) {
  try {
    final decoded = jsonDecode(json);
    if (decoded is! List) return const [];
    return [
      for (final tag in decoded)
        if (tag is String) tag,
    ];
  } on FormatException {
    return const [];
  }
}

/// Trims, drops empties and duplicates (case-insensitively, first spelling
/// wins).
List<String> normalizeAttachmentTags(Iterable<String> tags) {
  final seen = <String>{};
  return [
    for (final raw in tags)
      if (raw.trim() case final tag when tag.isNotEmpty)
        if (seen.add(tag.toLowerCase())) tag,
  ];
}

class AttachmentRepository {
  AttachmentRepository(this._db);

  final AppDatabase _db;

  Stream<List<Attachment>> watch(AttachmentScope scope) {
    final query = _db.select(_db.attachmentsTable);
    switch (scope) {
      case GeneralAttachments():
        query.where((t) => t.groupId.isNull() & t.studentId.isNull());
      case GroupAttachments(:final groupId):
        query.where((t) => t.groupId.equals(groupId) & t.studentId.isNull());
      case LessonAttachments(:final groupId, :final date):
        query.where(
          (t) =>
              t.groupId.equals(groupId) &
              t.studentId.isNull() &
              t.lessonDate.equals(date),
        );
      case StudentAttachments(:final studentId):
        query.where((t) => t.studentId.equals(studentId));
    }
    query.orderBy([
      (t) => OrderingTerm.asc(t.title.collate(Collate.noCase)),
      (t) => OrderingTerm.asc(t.id),
    ]);
    return query.watch();
  }

  /// Every tag in the library, to suggest while editing.
  Future<List<String>> allTags() async {
    final rows = await (_db.selectOnly(
      _db.attachmentsTable,
      distinct: true,
    )..addColumns([_db.attachmentsTable.tagsJson])).get();
    final tags = normalizeAttachmentTags([
      for (final row in rows)
        ...decodeAttachmentTags(row.read(_db.attachmentsTable.tagsJson)!),
    ]);
    tags.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return tags;
  }

  Future<Attachment?> get(int id) => (_db.select(
    _db.attachmentsTable,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> add({
    required String title,
    required String fileName,
    required int sizeBytes,
    required String fileSha256,
    required String fileKey,
    required AttachmentScope scope,
    String? note,
    String? annotationsJson,
    List<String> tags = const [],
  }) {
    final (groupId, studentId, lessonDate) = switch (scope) {
      GeneralAttachments() => (null, null, null),
      GroupAttachments(:final groupId) => (groupId, null, null),
      LessonAttachments(:final groupId, :final date) => (groupId, null, date),
      StudentAttachments(:final studentId) => (null, studentId, null),
    };
    return _db
        .into(_db.attachmentsTable)
        .insert(
          AttachmentsTableCompanion.insert(
            title: _title(title, fileName),
            fileName: fileName,
            sizeBytes: sizeBytes,
            fileSha256: fileSha256,
            fileKey: fileKey,
            note: Value(_note(note)),
            annotationsJson: Value(annotationsJson),
            tagsJson: Value(jsonEncode(normalizeAttachmentTags(tags))),
            groupId: Value(groupId),
            studentId: Value(studentId),
            lessonDate: Value(lessonDate),
          ),
        );
  }

  /// Refuse to overwrite edits made since this editor opened or last saved.
  Future<bool> updateAnnotations({
    required int id,
    required String expected,
    required String replacement,
  }) async {
    final count =
        await (_db.update(_db.attachmentsTable)..where(
              (t) => t.id.equals(id) & t.annotationsJson.equals(expected),
            ))
            .write(
              AttachmentsTableCompanion(annotationsJson: Value(replacement)),
            );
    return count == 1;
  }

  /// Updates what the teacher can edit. [lessonDate] only applies to a group
  /// file; pass `null` to untie it from a lesson.
  Future<void> updateDetails(
    Attachment attachment, {
    required String title,
    required String? note,
    required List<String> tags,
    required DateTime? lessonDate,
  }) async {
    final date = attachment.groupId == null || attachment.studentId != null
        ? null
        : lessonDate == null
        ? null
        : DateTime(lessonDate.year, lessonDate.month, lessonDate.day);
    await (_db.update(
      _db.attachmentsTable,
    )..where((t) => t.id.equals(attachment.id))).write(
      AttachmentsTableCompanion(
        title: Value(_title(title, attachment.fileName)),
        note: Value(_note(note)),
        tagsJson: Value(jsonEncode(normalizeAttachmentTags(tags))),
        lessonDate: Value(date),
      ),
    );
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.attachmentsTable)..where((t) => t.id.equals(id))).go();

  /// Hashes of every stored attachment file, for the document cleanup.
  Future<Set<String>> referencedDocumentHashes() async {
    final rows = await (_db.selectOnly(
      _db.attachmentsTable,
    )..addColumns([_db.attachmentsTable.fileSha256])).get();
    return {for (final row in rows) row.read(_db.attachmentsTable.fileSha256)!};
  }

  static String _title(String title, String fileName) {
    final trimmed = title.trim();
    final value = trimmed.isEmpty ? fileName : trimmed;
    return value.length > 200 ? value.substring(0, 200) : value;
  }

  static String? _note(String? note) {
    final trimmed = note?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
