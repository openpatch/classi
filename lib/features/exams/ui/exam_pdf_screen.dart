import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:window_manager/window_manager.dart';

import '../../../shared/theme/window_theme.dart';
import '../../../shared/widgets/app_bar_title.dart';
import '../../../shared/widgets/app_updater.dart';
import '../../../shared/widgets/pdf_print_button.dart';
import '../../../shared/windows/desktop_window.dart';

final examWindowProvider = Provider((ref) {
  final preview = ExamPreviewWindow();
  ref.onDispose(preview.close);
  return preview;
});

class ExamPreviewWindow {
  final _window = DesktopWindow();
  int? _paper;

  bool isCurrent(int paper) => _paper == paper;

  void retainPaper(int id) {
    if (_paper != null && id != _paper) close();
    _paper = id;
  }

  void close() {
    _paper = null;
    _window.close();
  }

  Future<bool> open(
    int paper,
    File file,
    String title,
    String subtitle,
    int page,
    ThemeMode themeMode,
  ) async {
    if (!isCurrent(paper)) return false;
    final bounds = await windowManager.getBounds();
    if (!isCurrent(paper)) return false;
    return _window.open('exam', {
      'x': bounds.left + 24,
      'y': bounds.top + 24,
      'path': file.absolute.path,
      'title': title,
      'subtitle': subtitle,
      'page': page,
      'themeMode': themeMode.name,
    });
  }
}

/// Entry point for the private preview. No database or session is opened.
Future<void> runExamPreview() async {
  final data = await DesktopWindow.receive();
  await windowManager.setTitle('Classi · PDF');
  await windowManager.setSize(const Size(780, 720));
  if (data['x'] is num && data['y'] is num) {
    await windowManager.setPosition(
      Offset((data['x'] as num).toDouble(), (data['y'] as num).toDouble()),
    );
  }
  runApp(
    SeparateWindowTheme(
      mode: data['themeMode'],
      builder: (context, theme, frame) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Classi · PDF',
        theme: theme.light,
        darkTheme: theme.dark,
        themeMode: theme.mode,
        builder: (_, child) => frame(child!),
        home: ExamPdfScreen(
          file: File(data['path'] as String),
          title: data['title'] as String,
          subtitle: data['subtitle'] as String,
          page: data['page'] as int,
        ),
      ),
    ),
  );
  await WidgetsBinding.instance.endOfFrame;
  await windowManager.show();
  DesktopWindow.reportReady();
}

class ExamPdfScreen extends StatefulWidget {
  const ExamPdfScreen({
    required this.file,
    required this.title,
    required this.subtitle,
    this.page = 1,
    this.onDetach,
    super.key,
  });

  final File file;
  final String title;
  final String subtitle;
  final int page;
  final Future<bool> Function(int page)? onDetach;

  static Future<void> open(
    BuildContext context, {
    required File file,
    required String title,
    required String subtitle,
    required Future<bool> Function(int page) onDetach,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExamPdfScreen(
          file: file,
          title: title,
          subtitle: subtitle,
          onDetach: isDesktopPlatform ? onDetach : null,
        ),
      ),
    );
  }

  @override
  State<ExamPdfScreen> createState() => _ExamPdfScreenState();
}

class _ExamPdfScreenState extends State<ExamPdfScreen> {
  final _controller = PdfViewerController();
  bool _opening = false;

  Future<void> _detach() async {
    setState(() => _opening = true);
    final opened = await widget.onDetach!(
      _controller.isReady ? _controller.pageNumber ?? widget.page : widget.page,
    );
    if (!mounted) return;
    setState(() => _opening = false);
    if (ModalRoute.isCurrentOf(context) != true) return;
    if (opened) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('exam_window_failed'.tr())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(title: widget.title, subtitle: widget.subtitle),
        actions: [
          if (widget.onDetach != null)
            IconButton(
              tooltip: 'exam_open_window'.tr(),
              icon: const Icon(Icons.open_in_new),
              onPressed: _opening ? null : _detach,
            ),
          if (Navigator.canPop(context))
            PdfPrintButton(
              name: '${widget.title} · ${widget.subtitle}',
              loadBytes: widget.file.readAsBytes,
            ),
        ],
      ),
      body: PdfViewer.file(
        widget.file.path,
        controller: _controller,
        initialPageNumber: widget.page,
      ),
    );
  }
}
