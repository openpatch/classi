import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/theme/app_ui.dart';
import '../../../shared/widgets/surface_list_tile.dart';
import '../../annotations/board.dart';
import '../../materials/lesson_resources_section.dart';
import '../attachment_providers.dart';
import '../data/attachment_repository.dart';
import 'attachment_actions.dart';

/// The files of [scope] in a card with a heading and an add button, for
/// pages built from cards (group page).
class AttachmentsCard extends StatelessWidget {
  const AttachmentsCard({
    required this.scope,
    this.readOnly = false,
    super.key,
  });

  final AttachmentScope scope;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: appCardPadding,
        child: AttachmentList(scope: scope, readOnly: readOnly),
      ),
    );
  }
}

/// Heading, tag filter and the files of [scope].
class AttachmentList extends ConsumerStatefulWidget {
  const AttachmentList({
    required this.scope,
    this.readOnly = false,
    this.showHeading = true,
    super.key,
  });

  final AttachmentScope scope;
  final bool readOnly;
  final bool showHeading;

  @override
  ConsumerState<AttachmentList> createState() => _AttachmentListState();
}

class _AttachmentListState extends ConsumerState<AttachmentList> {
  String? _tag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final attachments = ref.watch(attachmentsProvider(widget.scope));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showHeading) ...[
          Row(
            children: [
              const Icon(Icons.folder_outlined),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Text(
                  'attachments'.tr(),
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (!widget.readOnly && widget.scope is LessonAttachments)
                PopupMenuButton<BoardTemplate>(
                  tooltip: 'ink_board'.tr(),
                  icon: const Icon(Icons.co_present_outlined),
                  itemBuilder: (_) => boardOptions(),
                  onSelected: (template) async {
                    final bytes = await boardPdf(template);
                    if (!context.mounted) return;
                    await openAnnotations(
                      context,
                      ref,
                      bytes,
                      template: template,
                      scope: widget.scope,
                    );
                  },
                ),
              if (!widget.readOnly)
                FilledButton.tonalIcon(
                  onPressed: () => addAttachments(context, ref, widget.scope),
                  icon: const Icon(Icons.add),
                  label: Text('attachment_add'.tr()),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
        ],
        attachments.when(
          data: (list) => _buildList(context, list),
          loading: () => const LinearProgressIndicator(),
          error: (error, _) => Text('$error'),
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context, List<Attachment> list) {
    if (list.isEmpty) {
      return Text(
        'attachments_empty'.tr(),
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    final tags = normalizeAttachmentTags([
      for (final attachment in list) ...attachmentTags(attachment),
    ])..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final tag = tags.contains(_tag) ? _tag : null;
    final visible = tag == null
        ? list
        : [
            for (final attachment in list)
              if (attachmentTags(attachment).contains(tag)) attachment,
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (tags.isNotEmpty) ...[
          Wrap(
            spacing: AppSpacing.small,
            runSpacing: AppSpacing.xSmall,
            children: [
              ChoiceChip(
                label: Text('all'.tr()),
                selected: tag == null,
                onSelected: (_) => setState(() => _tag = null),
              ),
              for (final t in tags)
                ChoiceChip(
                  avatar: const Icon(Icons.label_outline, size: 16),
                  label: Text(t),
                  selected: tag == t,
                  onSelected: (selected) =>
                      setState(() => _tag = selected ? t : null),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
        ],
        for (final attachment in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.small),
            child: AttachmentTile(
              attachment: attachment,
              readOnly: widget.readOnly,
            ),
          ),
      ],
    );
  }
}

enum _AttachmentAction { open, edit, export, delete }

class AttachmentTile extends ConsumerWidget {
  const AttachmentTile({
    required this.attachment,
    this.readOnly = false,
    super.key,
  });

  final Attachment attachment;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat.yMMMEd(context.locale.toLanguageTag());
    final tags = attachmentTags(attachment);
    final details = [
      if (attachment.lessonDate != null)
        'attachment_lesson_on'.tr(
          namedArgs: {'date': dateFormat.format(attachment.lessonDate!)},
        ),
      formatFileSize(attachment.sizeBytes),
      if (tags.isNotEmpty) tags.join(', '),
    ].join(' · ');
    final note = attachment.note;

    return SurfaceListTile(
      leading: Icon(
        attachment.annotationsJson == null
            ? attachmentIcon(attachment.fileName)
            : Icons.draw_outlined,
      ),
      title: Text(attachment.title, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        note == null ? details : '$details\n$note',
        maxLines: note == null ? 1 : 3,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => openAttachment(context, ref, attachment, readOnly: readOnly),
      trailing: PopupMenuButton<_AttachmentAction>(
        onSelected: (action) => switch (action) {
          _AttachmentAction.open => openAttachment(
            context,
            ref,
            attachment,
            readOnly: readOnly,
          ),
          _AttachmentAction.edit => editAttachment(context, ref, attachment),
          _AttachmentAction.export => exportAttachment(
            context,
            ref,
            attachment,
          ),
          _AttachmentAction.delete => deleteAttachment(
            context,
            ref,
            attachment,
          ),
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: _AttachmentAction.open,
            child: Text('attachment_open'.tr()),
          ),
          if (!readOnly)
            PopupMenuItem(
              value: _AttachmentAction.edit,
              child: Text('edit'.tr()),
            ),
          PopupMenuItem(
            value: _AttachmentAction.export,
            child: Text('attachment_export'.tr()),
          ),
          if (!readOnly)
            PopupMenuItem(
              value: _AttachmentAction.delete,
              child: Text('delete'.tr()),
            ),
        ],
      ),
    );
  }
}

/// The files of one lesson day of a group, in a bottom sheet (lesson mode).
Future<void> showLessonAttachmentsSheet(
  BuildContext context, {
  required int groupId,
  required DateTime date,
}) {
  return showModalBottomSheet<void>(
    routeSettings: const RouteSettings(name: 'lesson-attachments'),
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AttachmentList(scope: LessonAttachments(groupId, date)),
            const SizedBox(height: AppSpacing.small),
            LessonResourcesSection(groupId: groupId, date: date),
          ],
        ),
      ),
    ),
  );
}
