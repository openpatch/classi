import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../exams/data/exam_document_store.dart';
import '../exams/exam_providers.dart';
import 'data/attachment_repository.dart';
import 'data/attachment_store.dart';

final attachmentRepositoryProvider = Provider<AttachmentRepository>(
  (ref) => AttachmentRepository(ref.watch(databaseProvider)),
);

/// The open library's attachment store, or `null` without a library.
final attachmentStoreProvider = Provider<AttachmentStore?>((ref) {
  final path = ref.watch(selectedDatabasePathProvider);
  return path == null ? null : AttachmentStore(path);
});

final attachmentsProvider = StreamProvider.autoDispose
    .family<List<Attachment>, AttachmentScope>(
      (ref, scope) => ref.watch(attachmentRepositoryProvider).watch(scope),
    );

/// Deletes documents (exam PDFs and attachment files) that nothing in the
/// library refers to any more.
///
/// Exams and attachments share the documents folder, so the cleanup must
/// always know about both: either one alone would delete the other's files.
Future<void> collectLibraryDocumentGarbage(Ref ref) async {
  final path = ref.read(selectedDatabasePathProvider);
  if (path == null) return;
  try {
    final referenced = {
      ...await ref.read(examRepositoryProvider).referencedDocumentHashes(),
      ...await ref
          .read(attachmentRepositoryProvider)
          .referencedDocumentHashes(),
    };
    await ExamDocumentStore(path).collectGarbage(referenced);
  } on FileSystemException catch (error) {
    developer.log(
      'Document cleanup failed',
      name: 'classi.documents',
      error: error,
    );
  }
}

/// Runs [collectLibraryDocumentGarbage]; read it to trigger a cleanup from a
/// widget.
final documentGarbageCollectorProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => collectLibraryDocumentGarbage(ref),
);
