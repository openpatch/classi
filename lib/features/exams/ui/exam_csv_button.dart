import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../shared/utils/file_dialogs.dart';
import '../data/exam_repository.dart';
import '../domain/exam_csv.dart';

class ExamCsvButton extends ConsumerWidget {
  const ExamCsvButton({
    required this.papers,
    required this.roster,
    this.paperId,
    super.key,
  });
  final ExamPapers papers;
  final Iterable<int> roster;
  final int? paperId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton.icon(
    icon: const Icon(Icons.download_outlined),
    label: Text('exam_csv_export'.tr()),
    onPressed: () => _export(context, ref),
  );

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final csv = ExamCsv(papers, roster, paperId: paperId);
    final messenger = ScaffoldMessenger.of(context);
    if (csv.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text('exam_analysis_empty'.tr())),
      );
      return;
    }
    final format = await showDialog<ExamCsvFormat>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('exam_csv_export'.tr()),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (papers.all.length > 1)
              Text(
                (paperId == null ? 'exam_csv_all' : 'exam_csv_selected').tr(),
              ),
            Text('exam_csv_info'.tr()),
            for (final option in ExamCsvFormat.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('exam_csv_${option.name}'.tr()),
                subtitle: Text('exam_csv_${option.name}_hint'.tr()),
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr()),
          ),
        ],
      ),
    );
    if (format == null || !context.mounted) return;
    final session = ref.read(appSessionProvider);
    session.suspendBackgroundLock();
    try {
      final path = await saveBytesWithDialog(
        fileName: 'exam-${format.name}.csv',
        bytes: utf8.encode(csv.encode(format)),
        extensions: const ['csv'],
        mimeType: 'text/csv',
      );
      if (path != null && context.mounted) {
        messenger.showSnackBar(SnackBar(content: Text('export_success'.tr())));
      }
    } catch (_) {
      if (context.mounted) {
        messenger.showSnackBar(SnackBar(content: Text('export_failed'.tr())));
      }
    } finally {
      session.resumeBackgroundLock();
    }
  }
}
