import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/widgets/app_bar_title.dart';
import '../../../shared/widgets/pdf_print_button.dart';
import 'attachment_actions.dart';

/// Shows a decrypted PDF or image from memory; nothing is written to disk.
class AttachmentViewerScreen extends ConsumerStatefulWidget {
  const AttachmentViewerScreen({
    required this.attachment,
    required this.bytes,
    this.readOnly = false,
    super.key,
  });

  final Attachment attachment;
  final bool readOnly;
  final Uint8List bytes;

  static Future<void> open(
    BuildContext context, {
    required Attachment attachment,
    bool readOnly = false,
    required Uint8List bytes,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'attachment-preview'),
        builder: (_) => AttachmentViewerScreen(
          attachment: attachment,
          bytes: bytes,
          readOnly: readOnly,
        ),
      ),
    );
  }

  @override
  ConsumerState<AttachmentViewerScreen> createState() =>
      _AttachmentViewerScreenState();
}

class _AttachmentViewerScreenState
    extends ConsumerState<AttachmentViewerScreen> {
  final controller = PdfViewerController();

  @override
  Widget build(BuildContext context) {
    final attachment = widget.attachment;
    final bytes = widget.bytes;
    final isPdf = attachmentKindOf(attachment.fileName) == AttachmentKind.pdf;
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          title: attachment.title,
          subtitle: attachment.fileName,
        ),
        actions: [
          if (isPdf ||
              RegExp(
                r'\.(png|jpe?g)$',
                caseSensitive: false,
              ).hasMatch(attachment.fileName))
            IconButton(
              tooltip: 'ink_annotate'.tr(),
              icon: const Icon(Icons.draw_outlined),
              onPressed: () => openAnnotations(
                context,
                ref,
                bytes,
                source: attachment,
                readOnly: widget.readOnly,
                initialPage: controller.isReady
                    ? controller.pageNumber ?? 1
                    : 1,
              ),
            ),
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
          ? PdfViewer.data(
              bytes,
              controller: controller,
              sourceName: 'attachment-${attachment.id}',
            )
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
