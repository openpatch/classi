import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/widgets/app_bar_title.dart';
import '../../../shared/widgets/pdf_print_button.dart';
import 'attachment_actions.dart';

/// Shows a decrypted PDF or image from memory; nothing is written to disk.
class AttachmentViewerScreen extends ConsumerWidget {
  const AttachmentViewerScreen({
    required this.attachment,
    required this.bytes,
    super.key,
  });

  final Attachment attachment;
  final Uint8List bytes;

  static Future<void> open(
    BuildContext context, {
    required Attachment attachment,
    required Uint8List bytes,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            AttachmentViewerScreen(attachment: attachment, bytes: bytes),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPdf = attachmentKindOf(attachment.fileName) == AttachmentKind.pdf;
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          title: attachment.title,
          subtitle: attachment.fileName,
        ),
        actions: [
          if (isPdf)
            PdfPrintButton(name: attachment.fileName, loadBytes: () => bytes),
          IconButton(
            onPressed: () => exportAttachment(context, ref, attachment),
            icon: const Icon(Icons.download_outlined),
            tooltip: 'attachment_export'.tr(),
          ),
        ],
      ),
      body: isPdf
          ? PdfViewer.data(bytes, sourceName: 'attachment-${attachment.id}')
          : InteractiveViewer(
              maxScale: 8,
              child: Center(
                child: Image.memory(
                  bytes,
                  errorBuilder: (context, _, _) =>
                      Text('attachment_preview_failed'.tr()),
                ),
              ),
            ),
    );
  }
}
