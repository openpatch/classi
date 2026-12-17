import 'dart:typed_data';

import '../../core/database/app_database.dart';
import '../attachments/data/attachment_repository.dart';
import '../attachments/data/attachment_store.dart';

/// One writer per editor. A first save creates a copy and later saves update
/// only that copy, even when the editor started from a regular attachment.
class AnnotationWriter {
  AnnotationWriter({
    required this.repository,
    required this.store,
    required this.scope,
    required this.title,
    required this.source,
    required this.bytes,
  }) : _expected = source?.annotationsJson,
       _id = source?.annotationsJson == null ? null : source?.id;

  final AttachmentRepository repository;
  final AttachmentStore store;
  final AttachmentScope scope;
  final String title;
  final Attachment? source;
  final Uint8List bytes;
  int? _id;
  String? _expected;

  Future<void> save(String json) async {
    final id = _id;
    if (id == null) {
      final original = source;
      final file = original == null
          ? await store.put(bytes)
          : StoredAttachmentFile(
              sha256: original.fileSha256,
              key: original.fileKey,
            );
      _id = await repository.add(
        title: title,
        fileName: original?.fileName ?? 'Whiteboard.pdf',
        fileSha256: file.sha256,
        fileKey: file.key,
        sizeBytes: bytes.length,
        scope: scope,
        tags: original == null ? const [] : attachmentTags(original),
        annotationsJson: json,
      );
    } else {
      final updated = await repository.updateAnnotations(
        id: id,
        expected: _expected!,
        replacement: json,
      );
      if (!updated) throw const AnnotationConflict();
    }
    _expected = json;
  }
}

class AnnotationConflict implements Exception {
  const AnnotationConflict();
}
