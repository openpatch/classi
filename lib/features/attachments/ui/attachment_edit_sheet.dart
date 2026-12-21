import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../data/attachment_repository.dart';

typedef AttachmentEditResult = ({
  String title,
  String? note,
  List<String> tags,
  DateTime? lessonDate,
});

/// Name, note, tags and, for a group file, the lesson day of an attachment.
Future<AttachmentEditResult?> showAttachmentEditSheet({
  required BuildContext context,
  required Attachment attachment,
  List<String> tagSuggestions = const [],
}) {
  return showModalBottomSheet<AttachmentEditResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _AttachmentEditSheet(
      attachment: attachment,
      tagSuggestions: tagSuggestions,
    ),
  );
}

class _AttachmentEditSheet extends StatefulWidget {
  const _AttachmentEditSheet({
    required this.attachment,
    required this.tagSuggestions,
  });

  final Attachment attachment;
  final List<String> tagSuggestions;

  @override
  State<_AttachmentEditSheet> createState() => _AttachmentEditSheetState();
}

class _AttachmentEditSheetState extends State<_AttachmentEditSheet> {
  late final TextEditingController _title;
  late final TextEditingController _note;
  final _tagInput = TextEditingController();
  late List<String> _tags;
  late DateTime? _lessonDate;

  bool get _canLinkLesson =>
      widget.attachment.groupId != null && widget.attachment.studentId == null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.attachment.title);
    _note = TextEditingController(text: widget.attachment.note);
    _tags = attachmentTags(widget.attachment);
    _lessonDate = widget.attachment.lessonDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    _tagInput.dispose();
    super.dispose();
  }

  void _addTag(String value) {
    setState(() {
      _tags = normalizeAttachmentTags([..._tags, value]);
      _tagInput.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat.yMMMEd(context.locale.toLanguageTag());
    final lowerTags = {for (final tag in _tags) tag.toLowerCase()};
    final suggestions = [
      for (final tag in widget.tagSuggestions)
        if (!lowerTags.contains(tag.toLowerCase())) tag,
    ];

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 8,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('attachment_edit'.tr(), style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              widget.attachment.fileName,
              style: theme.textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              maxLength: 200,
              decoration: InputDecoration(labelText: 'attachment_title'.tr()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              minLines: 2,
              maxLines: 6,
              decoration: InputDecoration(labelText: 'attachment_note'.tr()),
            ),
            const SizedBox(height: 16),
            Text('attachment_tags'.tr(), style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            if (_tags.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final tag in _tags)
                    InputChip(
                      label: Text(tag),
                      onDeleted: () => setState(
                        () => _tags = [
                          for (final t in _tags)
                            if (t != tag) t,
                        ],
                      ),
                    ),
                ],
              ),
            TextField(
              controller: _tagInput,
              decoration: InputDecoration(
                hintText: 'attachment_tag_hint'.tr(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _addTag(_tagInput.text),
                ),
              ),
              onSubmitted: _addTag,
            ),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final tag in suggestions)
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 16),
                      label: Text(tag),
                      onPressed: () => _addTag(tag),
                    ),
                ],
              ),
            ],
            if (_canLinkLesson) ...[
              const SizedBox(height: 16),
              Text('attachment_lesson'.tr(), style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickLessonDate,
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        _lessonDate == null
                            ? 'attachment_no_lesson'.tr()
                            : dateFormat.format(_lessonDate!),
                      ),
                    ),
                  ),
                  if (_lessonDate != null)
                    IconButton(
                      onPressed: () => setState(() => _lessonDate = null),
                      icon: const Icon(Icons.close),
                      tooltip: 'attachment_unlink_lesson'.tr(),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('cancel'.tr()),
                ),
                const SizedBox(width: 12),
                FilledButton(onPressed: _save, child: Text('save'.tr())),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickLessonDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lessonDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _lessonDate = picked);
  }

  void _save() {
    // A tag typed but not confirmed is still meant to be kept.
    final tags = normalizeAttachmentTags([..._tags, _tagInput.text]);
    Navigator.of(context).pop((
      title: _title.text,
      note: _note.text,
      tags: tags,
      lessonDate: _canLinkLesson ? _lessonDate : null,
    ));
  }
}
