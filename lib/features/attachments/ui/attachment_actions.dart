import 'dart:developer' as developer;
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/utils/file_dialogs.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_updater.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../annotations/annotation_data.dart';
import '../../annotations/annotation_screen.dart';
import '../../annotations/annotation_window.dart';
import '../../annotations/board.dart';
import '../../annotations/annotation_writer.dart';
import '../../annotations/image_input.dart';
import '../../annotations/ink_export.dart';
import '../attachment_providers.dart';
import '../data/attachment_repository.dart';
import '../data/attachment_store.dart';
import 'attachment_edit_sheet.dart';
import 'attachment_viewer_screen.dart';

/// Lets the teacher pick files and stores them, encrypted, in [scope].
/// A single file opens the edit sheet right away so it can be named and
/// tagged.
Future<void> addAttachments(
  BuildContext context,
  WidgetRef ref,
  AttachmentScope scope,
) async {
  final store = ref.read(attachmentStoreProvider);
  if (store == null) return;
  final session = ref.read(appSessionProvider);
  session.suspendBackgroundLock();
  List<PlatformFile> picked;
  try {
    picked = await FilePicker.pickFiles();
  } finally {
    session.resumeBackgroundLock();
  }
  if (picked.isEmpty || !context.mounted) return;

  final repository = ref.read(attachmentRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);
  final added = <int>[];
  final tooLarge = <String>[];
  for (final file in picked) {
    try {
      final length = await file.length();
      if (length != null && length > maxAttachmentBytes) {
        tooLarge.add(file.name);
        continue;
      }
      final bytes = await file.readAsBytes();
      final stored = await store.put(bytes);
      final fileName = _limit(file.name, 255);
      added.add(
        await repository.add(
          title: p.basenameWithoutExtension(fileName),
          fileName: fileName,
          sizeBytes: bytes.length,
          fileSha256: stored.sha256,
          fileKey: stored.key,
          scope: scope,
        ),
      );
    } on AttachmentTooLargeException {
      tooLarge.add(file.name);
    } catch (error, stackTrace) {
      developer.log(
        'Adding a file failed',
        name: 'classi.attachments',
        error: error,
        stackTrace: stackTrace,
      );
      if (context.mounted) {
        showErrorSnackBar(
          context,
          'attachment_add_failed'.tr(namedArgs: {'name': file.name}),
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  if (tooLarge.isNotEmpty) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'attachment_too_large'.tr(
            namedArgs: {
              'names': tooLarge.join(', '),
              'limit': formatFileSize(maxAttachmentBytes),
            },
          ),
        ),
      ),
    );
  }
  if (added.length == 1 && context.mounted) {
    final attachment = await repository.get(added.single);
    if (attachment != null && context.mounted) {
      await editAttachment(context, ref, attachment);
    }
  } else if (added.length > 1) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'attachments_added'.tr(namedArgs: {'count': '${added.length}'}),
        ),
      ),
    );
  }
}

Future<void> editAttachment(
  BuildContext context,
  WidgetRef ref,
  Attachment attachment,
) async {
  final repository = ref.read(attachmentRepositoryProvider);
  final suggestions = await repository.allTags();
  if (!context.mounted) return;
  final result = await showAttachmentEditSheet(
    context: context,
    attachment: attachment,
    tagSuggestions: suggestions,
  );
  if (result == null) return;
  await repository.updateDetails(
    attachment,
    title: result.title,
    note: result.note,
    tags: result.tags,
    lessonDate: result.lessonDate,
  );
}

Future<void> deleteAttachment(
  BuildContext context,
  WidgetRef ref,
  Attachment attachment,
) async {
  final confirmed = await showConfirmDialog(
    context: context,
    title: 'confirm_delete'.tr(namedArgs: {'name': attachment.title}),
    body: 'attachment_delete_body'.tr(),
  );
  if (!confirmed) return;
  await ref.read(attachmentRepositoryProvider).delete(attachment.id);
  await ref.read(documentGarbageCollectorProvider)();
}

/// Decrypts [attachment], or tells the teacher why it cannot.
Future<Uint8List?> _decrypt(
  BuildContext context,
  WidgetRef ref,
  Attachment attachment,
) async {
  final bytes = await ref
      .read(attachmentStoreProvider)
      ?.read(hash: attachment.fileSha256, key: attachment.fileKey);
  if (bytes == null && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('attachment_missing'.tr())));
  }
  return bytes;
}

/// Shows PDFs and images inside the app, straight from memory. Anything else
/// goes to another app: on desktop through a short-lived decrypted copy, on
/// mobile through the share sheet.
Future<void> openAttachment(
  BuildContext context,
  WidgetRef ref,
  Attachment attachment, {
  bool readOnly = false,
}) async {
  final bytes = await _decrypt(context, ref, attachment);
  if (bytes == null || !context.mounted) return;
  if (attachment.annotationsJson != null) {
    await openAnnotations(
      context,
      ref,
      bytes,
      source: attachment,
      readOnly: readOnly,
    );
    return;
  }
  final kind = attachmentKindOf(attachment.fileName);
  if (kind == AttachmentKind.pdf || kind == AttachmentKind.image) {
    await AttachmentViewerScreen.open(
      context,
      attachment: attachment,
      readOnly: readOnly,
      bytes: bytes,
    );
    return;
  }
  await _handOff(
    context,
    attachment.fileName,
    attachment.title,
    bytes,
    openExternally: true,
  );
}

AttachmentScope _sourceScope(Attachment source) {
  if (source.studentId case final int id) return StudentAttachments(id);
  if (source.groupId case final int id) {
    final date = source.lessonDate;
    return date == null ? GroupAttachments(id) : LessonAttachments(id, date);
  }
  return const GeneralAttachments();
}

/// Opens a temporary editor, an existing editable copy, or a new lesson board.
Future<void> openAnnotations(
  BuildContext context,
  WidgetRef ref,
  Uint8List bytes, {
  Attachment? source,
  AttachmentScope? scope,
  BoardTemplate? template,
  int initialPage = 1,
  bool readOnly = false,
}) async {
  final store = ref.read(attachmentStoreProvider);
  final repository = ref.read(attachmentRepositoryProvider);
  final isPdf =
      source == null || attachmentKindOf(source.fileName) == AttachmentKind.pdf;
  final writer = readOnly || store == null
      ? null
      : AnnotationWriter(
          repository: repository,
          store: store,
          scope: scope ?? _sourceScope(source!),
          title: source == null
              ? 'ink_board'.tr()
              : '${source.title} · ${'ink_copy'.tr()}',
          source: source,
          bytes: bytes,
        );
  AnnotationData? initial;
  if (source?.annotationsJson case final String json) {
    try {
      initial = await AnnotationData.decode(json);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('ink_restore_failed'.tr())));
      }
      return;
    }
  }
  if (!context.mounted) return;
  final navigator = Navigator.of(context);
  final window = ref.read(annotationWindowProvider);
  final session = ref.read(appSessionProvider);
  final language = context.locale.languageCode;
  final themeMode = ref.read(themeModeProvider);
  final title = source?.title ?? 'ink_board'.tr();
  final name = source == null ? 'Whiteboard.pdf' : _annotatedName(source);
  Future<void> export(Uint8List data) async {
    if (!navigator.mounted) return;
    await _handOff(navigator.context, name, title, data, openExternally: false);
  }

  Future<Uint8List?> pickImage() async {
    session.suspendBackgroundLock();
    try {
      return await pickImageFile();
    } finally {
      session.resumeBackgroundLock();
    }
  }

  Future<void> showEditor([Map<String, dynamic>? transfer]) {
    return navigator.push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'annotation-editor'),
        builder: (context) => AnnotationScreen(
          bytes: bytes,
          isPdf: isPdf,
          initialPage: transfer == null ? initialPage : 1,
          initial: transfer == null ? initial : null,
          template: template,
          transfer: transfer,
          onPickImage: pickImage,
          onSave: writer?.save,
          onExport: export,
          onMove: !isDesktopPlatform
              ? null
              : (state) => window.open(
                  bytes: bytes,
                  isPdf: isPdf,
                  language: language,
                  themeMode: themeMode,
                  state: state,
                  pickImage: pickImage,
                  save: writer?.save,
                  export: export,
                  activity: session.registerActivity,
                  bringBack: (drawing) {
                    if (navigator.mounted) showEditor(drawing);
                  },
                ),
        ),
      ),
    );
  }

  await showEditor();
}

/// Saves a decrypted copy where the teacher chooses (desktop) or shares it
/// (mobile).
Future<void> exportAttachment(
  BuildContext context,
  WidgetRef ref,
  Attachment attachment,
) async {
  final bytes = await _decrypt(context, ref, attachment);
  if (bytes == null || !context.mounted) return;
  if (attachment.annotationsJson case final String json) {
    try {
      final result = await exportSavedAnnotations(
        bytes,
        await AnnotationData.decode(json),
        isPdf: attachmentKindOf(attachment.fileName) == AttachmentKind.pdf,
        cancelled: () => !context.mounted,
      );
      if (context.mounted) {
        await _handOff(
          context,
          _annotatedName(attachment),
          attachment.title,
          result,
          openExternally: false,
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('export_failed'.tr())));
      }
    }
    return;
  }
  await _handOff(
    context,
    attachment.fileName,
    attachment.title,
    bytes,
    openExternally: false,
  );
}

String _annotatedName(Attachment attachment) {
  final extension = attachmentKindOf(attachment.fileName) == AttachmentKind.pdf
      ? 'pdf'
      : 'png';
  return '${p.basenameWithoutExtension(attachment.fileName)}-annotated.$extension';
}

Future<void> _handOff(
  BuildContext context,
  String fileName,
  String title,
  Uint8List bytes, {
  required bool openExternally,
}) async {
  final session = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(appSessionProvider);
  final messenger = ScaffoldMessenger.of(context);
  try {
    if (Platform.isAndroid || Platform.isIOS) {
      final copy = await _decryptedCopy(fileName, bytes);
      session.suspendBackgroundLock();
      try {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(copy.path, mimeType: mimeTypeOf(fileName))],
            subject: title,
          ),
        );
      } finally {
        session.resumeBackgroundLock();
      }
      return;
    }

    if (openExternally) {
      final copy = await _decryptedCopy(fileName, bytes);
      if (!await launchUrl(Uri.file(copy.path))) {
        messenger.showSnackBar(
          SnackBar(content: Text('attachment_open_failed'.tr())),
        );
      }
      return;
    }

    session.suspendBackgroundLock();
    Uri? target;
    try {
      target = await saveBytesWithDialog(
        fileName: fileName,
        bytes: bytes,
        mimeType: mimeTypeOf(fileName),
      );
    } finally {
      session.resumeBackgroundLock();
    }
    if (target == null) return;
    messenger.showSnackBar(SnackBar(content: Text('export_success'.tr())));
  } catch (error, stackTrace) {
    developer.log(
      'Handing a file over failed',
      name: 'classi.attachments',
      error: error,
      stackTrace: stackTrace,
    );
    if (context.mounted) {
      showErrorSnackBar(
        context,
        'attachment_open_failed'.tr(),
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

/// Writes [bytes] to a fresh folder in the temporary directory, after
/// clearing out the copies earlier opens left behind, so decrypted files do
/// not pile up there.
Future<File> _decryptedCopy(String fileName, Uint8List bytes) async {
  final root = Directory(
    p.join((await getTemporaryDirectory()).path, 'classi-open'),
  );
  await clearDecryptedCopies(root);
  final random = Random.secure();
  final folder = Directory(
    p.join(
      root.path,
      List.generate(8, (_) => random.nextInt(16).toRadixString(16)).join(),
    ),
  );
  await folder.create(recursive: true);
  final file = File(p.join(folder.path, p.basename(fileName)));
  await file.writeAsBytes(bytes, flush: true);
  return file;
}

/// Removes decrypted copies left in [root]. A copy another app still holds
/// open (Windows) is skipped and removed next time.
Future<void> clearDecryptedCopies(Directory root) async {
  if (!await root.exists()) return;
  await for (final entity in root.list()) {
    try {
      await entity.delete(recursive: true);
    } on FileSystemException {
      // Still in use.
    }
  }
}

enum AttachmentKind { pdf, image, document, spreadsheet, presentation, other }

AttachmentKind attachmentKindOf(String fileName) =>
    switch (p.extension(fileName).toLowerCase()) {
      '.pdf' => AttachmentKind.pdf,
      '.png' ||
      '.jpg' ||
      '.jpeg' ||
      '.gif' ||
      '.webp' ||
      '.bmp' => AttachmentKind.image,
      '.doc' ||
      '.docx' ||
      '.odt' ||
      '.txt' ||
      '.md' ||
      '.rtf' ||
      '.typ' => AttachmentKind.document,
      '.xls' || '.xlsx' || '.ods' || '.csv' => AttachmentKind.spreadsheet,
      '.ppt' || '.pptx' || '.odp' || '.key' => AttachmentKind.presentation,
      _ => AttachmentKind.other,
    };

IconData attachmentIcon(String fileName) =>
    switch (attachmentKindOf(fileName)) {
      AttachmentKind.pdf => Icons.picture_as_pdf_outlined,
      AttachmentKind.image => Icons.image_outlined,
      AttachmentKind.document => Icons.description_outlined,
      AttachmentKind.spreadsheet => Icons.table_chart_outlined,
      AttachmentKind.presentation => Icons.slideshow_outlined,
      AttachmentKind.other => Icons.insert_drive_file_outlined,
    };

String mimeTypeOf(String fileName) => switch (p
    .extension(fileName)
    .toLowerCase()) {
  '.pdf' => 'application/pdf',
  '.png' => 'image/png',
  '.jpg' || '.jpeg' => 'image/jpeg',
  '.gif' => 'image/gif',
  '.webp' => 'image/webp',
  '.txt' || '.md' || '.typ' => 'text/plain',
  '.csv' => 'text/csv',
  '.docx' =>
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  '.xlsx' =>
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  '.pptx' =>
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  '.odt' => 'application/vnd.oasis.opendocument.text',
  '.ods' => 'application/vnd.oasis.opendocument.spreadsheet',
  '.odp' => 'application/vnd.oasis.opendocument.presentation',
  _ => 'application/octet-stream',
};

String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB'];
  var size = bytes / 1024;
  var unit = 0;
  while (size >= 1024 && unit < units.length - 1) {
    size /= 1024;
    unit++;
  }
  return '${size.toStringAsFixed(size < 10 ? 1 : 0)} ${units[unit]}';
}

String _limit(String value, int length) {
  if (value.length <= length) return value;
  final extension = p.extension(value);
  return value.substring(0, length - extension.length) + extension;
}
