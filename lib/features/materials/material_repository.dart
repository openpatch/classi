import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../attachments/data/attachment_repository.dart';

/// A web page or textbook passage to put on a lesson day.
typedef ResourceDraft = ({String title, String? url});

/// A rendered document, already stored encrypted in the library.
typedef RenderedDocument = ({
  String title,
  String fileName,
  int sizeBytes,
  String fileSha256,
  String fileKey,
  String sourcePath,
});

/// Puts teaching units from the material folder on lesson days.
class LessonMaterialRepository {
  LessonMaterialRepository(this._db);

  final AppDatabase _db;

  Stream<List<LessonResource>> watchResources(int groupId, DateTime date) =>
      (_db.select(_db.lessonResourcesTable)
            ..where(
              (t) =>
                  t.groupId.equals(groupId) & t.lessonDate.equals(_day(date)),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .watch();

  Future<void> deleteResource(int id) => (_db.delete(
    _db.lessonResourcesTable,
  )..where((t) => t.id.equals(id))).go();

  /// Puts the documents and resources of [unitPath] on [date].
  ///
  /// Taking a unit over again refreshes what it brought along before instead
  /// of adding everything twice. Annotated copies are left alone: they keep
  /// showing the version that was written on.
  Future<void> importUnit({
    required int groupId,
    required DateTime date,
    required String unitPath,
    required String? commit,
    required List<RenderedDocument> documents,
    required List<ResourceDraft> resources,
  }) => _db.transaction(() async {
    final day = _day(date);
    final attachments = AttachmentRepository(_db);
    for (final document in documents) {
      final updated =
          await (_db.update(_db.attachmentsTable)..where(
                (t) =>
                    t.groupId.equals(groupId) &
                    t.lessonDate.equals(day) &
                    t.sourcePath.equals(document.sourcePath) &
                    t.annotationsJson.isNull(),
              ))
              .write(
                AttachmentsTableCompanion(
                  fileName: Value(document.fileName),
                  sizeBytes: Value(document.sizeBytes),
                  fileSha256: Value(document.fileSha256),
                  fileKey: Value(document.fileKey),
                  sourceCommit: Value(commit),
                ),
              );
      if (updated > 0) continue;
      final id = await attachments.add(
        title: document.title,
        fileName: document.fileName,
        sizeBytes: document.sizeBytes,
        fileSha256: document.fileSha256,
        fileKey: document.fileKey,
        scope: LessonAttachments(groupId, day),
      );
      await (_db.update(
        _db.attachmentsTable,
      )..where((t) => t.id.equals(id))).write(
        AttachmentsTableCompanion(
          sourcePath: Value(document.sourcePath),
          sourceCommit: Value(commit),
        ),
      );
    }

    await (_db.delete(_db.lessonResourcesTable)..where(
          (t) =>
              t.groupId.equals(groupId) &
              t.lessonDate.equals(day) &
              t.sourcePath.equals(unitPath),
        ))
        .go();
    for (final resource in resources) {
      final title = resource.title.trim();
      if (title.isEmpty) continue;
      await _db
          .into(_db.lessonResourcesTable)
          .insert(
            LessonResourcesTableCompanion.insert(
              groupId: groupId,
              lessonDate: day,
              title: title.length > 300 ? title.substring(0, 300) : title,
              url: Value(resource.url),
              sourcePath: Value(unitPath),
            ),
          );
    }
  });

  static DateTime _day(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
