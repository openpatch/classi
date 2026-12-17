import 'dart:async';
import 'package:flutter/services.dart';
import 'package:pasteboard/pasteboard.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:window_manager/window_manager.dart';

import '../../shared/widgets/confirm_dialog.dart';
import 'annotation_data.dart';
import 'annotation_writer.dart';
import 'board.dart';
import 'image_input.dart';
import 'ink.dart';
import 'ink_export.dart';
import 'ink_layer.dart';
import 'page_columns.dart';

class AnnotationScreen extends StatefulWidget {
  const AnnotationScreen({
    required this.bytes,
    required this.isPdf,
    required this.onExport,
    this.initialPage = 1,
    this.initial,
    this.transfer,
    this.returnRequest,
    this.onMove,
    this.onSave,
    this.onPickImage,
    super.key,
  });

  final Future<Uint8List?> Function()? onPickImage;
  final Uint8List bytes;
  final bool isPdf;
  final int initialPage;
  final AnnotationData? initial;
  final Map<String, dynamic>? transfer;
  final ValueNotifier<int>? returnRequest;
  final Future<bool> Function(Map<String, dynamic>)? onMove;
  final Future<void> Function(String json)? onSave;
  final Future<void> Function(Uint8List bytes) onExport;

  @override
  State<AnnotationScreen> createState() => _AnnotationScreenState();
}

class _AnnotationScreenState extends State<AnnotationScreen> {
  final _boards = <PdfDocument>[];
  late final _ink = widget.transfer == null
      ? InkDocument(widget.initial?.pages ?? const {})
      : InkDocument.fromWindow(widget.transfer!['ink'] as Map<String, dynamic>);
  late final _image = TransformationController();
  bool get _detached => widget.returnRequest != null;
  bool _moving = false;
  bool _fullScreen = false;
  late final _templates = [...?widget.initial?.boards];
  late bool _saved = widget.initial != null;
  late bool _restoring = _templates.isNotEmpty;
  bool _restoreStarted = false;
  bool _restoreFailed = false;
  int _lastSaved = 0;
  int get _revision => _ink.revision + _templates.length;
  bool get _dirty =>
      _saved ? _revision != _lastSaved : _ink.hasInk || _templates.isNotEmpty;
  Timer? _timer;
  Future<void>? _pending;
  bool _saveFailed = false;
  bool _closing = false;
  final _pdf = PdfViewerController();
  late final _source = 'annotation-${identityHashCode(this)}';
  final _layers = <int, GlobalKey>{};
  final _viewport = GlobalKey();
  bool _penOnly = false;
  late final _companions = <int, int>{...?widget.initial?.companions};
  bool _columns = false;
  late int _touchedPage = widget.initialPage;

  int get _currentPage => _columns
      ? columnPage(_pdf.visibleRect, _pdf.layout.pageLayouts, _touchedPage)
      : _pdf.pageNumber ?? 1;

  PdfPageLayout _layoutColumns(List<PdfPage> pages, PdfViewerParams params) {
    // During restore pdfrx lays out the source once before boards are loaded.
    return twoColumnLayout(
      [for (final page in pages) Size(page.width, page.height)],
      params.margin,
      {
        for (final pair in _companions.entries)
          if (pair.value <= pages.length) pair.key: pair.value,
      },
    );
  }

  Future<void> _showRow(int page) async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_pdf.isReady || page > _pdf.layout.pageLayouts.length) {
      return;
    }
    _touchedPage = page;
    if (_columns) {
      await _pdf.goToArea(
        rect: columnRow(_pdf.layout.pageLayouts, page).inflate(8),
        anchor: PdfPageAnchor.all,
        duration: Duration.zero,
      );
    } else {
      await _pdf.goToPage(pageNumber: page, duration: Duration.zero);
    }
  }

  Future<void> _toggleColumns() async {
    if (!_pdf.isReady || _ink.drawing || _moving || _busy || _restoring) return;
    final page = _currentPage;
    setState(() => _columns = !_columns);
    _pdf.invalidate();
    await _showRow(page);
  }

  InkTool _tool = InkTool.pen;
  static const _colors = [
    Color(0xffc62828),
    Color(0xff145ac4),
    Color(0xff00804a),
    Color(0xffffcd00),
    Color(0xff181818),
    Color(0xffffffff),
  ];
  Color _pen = _colors.first;
  Color _marker = _colors[3];
  double _width = 4;
  bool _busy = false;
  bool _confirming = false;
  Color get _color => _tool == InkTool.highlighter ? _marker : _pen;

  @override
  void initState() {
    super.initState();
    final state = widget.transfer;
    if (state != null) {
      _templates.addAll(
        (state['boards'] as List).cast<String>().map(
          BoardTemplate.values.byName,
        ),
      );
      _companions.addAll(AnnotationData.readCompanions(state));
      _columns = state['columns'] == true;
      _touchedPage = state['touchedPage'] as int? ?? widget.initialPage;
      _saved = state['saved'] as bool;
      _penOnly = state['penOnly'] == true;
      _tool = InkTool.values.byName(state['tool'] as String);
      _width = (state['width'] as num).toDouble();
      _pen = Color(state['pen'] as int);
      _marker = Color(state['marker'] as int);
      if (state['image'] case final List matrix) {
        _image.value = Matrix4.fromList(matrix.cast<double>());
      }
    }
    _lastSaved = state?['dirty'] == true ? -1 : _revision;
    widget.returnRequest?.addListener(_returnToMain);
    if (_saved && _dirty && widget.onSave != null) _scheduleSave();
    _ink.addListener(_changed);
  }

  void _returnToMain() => unawaited(_move());

  Future<void> _move() async {
    if (_moving || _closing || _busy || _ink.drawing || _confirming) return;
    if (!_detached && (_restoring || _restoreFailed)) return;
    _timer?.cancel();
    setState(() => _moving = true);
    try {
      if (_pending != null) await _pending;
      if (!mounted) return;
      final state = <String, dynamic>{
        'ink': _ink.windowState(),
        'boards': [for (final board in _templates) board.name],
        'columns': _columns,
        'companions': AnnotationData.writeCompanions(_companions),
        'touchedPage': _touchedPage,
        'saved': _saved,
        'dirty': _dirty,
        'tool': _tool.name,
        'penOnly': _penOnly,
        'width': _width,
        'pen': _pen.toARGB32(),
        'marker': _marker.toARGB32(),
        if (!widget.isPdf) 'image': _image.value.storage.toList(),
        if (widget.isPdf && _pdf.isReady && !_restoring) ...{
          'left': _pdf.visibleRect.left,
          'top': _pdf.visibleRect.top,
          'zoom': _pdf.currentZoom,
        },
      };
      if (!await widget.onMove!(state)) throw StateError('Window unavailable');
      if (!_detached && mounted) {
        Navigator.of(context).popUntil(
          (route) =>
              route.settings.name != 'annotation-editor' &&
              route.settings.name != 'attachment-preview' &&
              route.settings.name != 'lesson-attachments',
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _moving = false);
      if (_saved && _dirty && !_saveFailed) _scheduleSave();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('ink_window_failed'.tr())));
    }
  }

  Future<void> _toggleFullScreen() async {
    await windowManager.setFullScreen(!_fullScreen);
    if (mounted) setState(() => _fullScreen = !_fullScreen);
  }

  void _changed() {
    if (_ink.drawing) return;
    if (!_dirty) return;
    if (_saved && widget.onSave != null && !_saveFailed) {
      _scheduleSave();
    }
  }

  void _scheduleSave() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 800), _save);
  }

  Future<void> _save() async {
    _timer?.cancel();
    if (_pending != null) return;
    if (_ink.drawing || widget.onSave == null || _restoring || _restoreFailed) {
      return;
    }
    final revision = _revision;
    final data = AnnotationData(
      pages: _ink.snapshot(),
      boards: List.of(_templates),
      companions: Map.of(_companions),
    );
    final first = !_saved;
    final operation = data.encode().then(widget.onSave!);
    setState(() {
      _pending = operation;
    });
    try {
      await operation;
      if (!mounted) return;
      _lastSaved = revision;
      _saved = true;
      _saveFailed = false;
      if (first) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('ink_saved'.tr())));
      }
      if (_dirty) _scheduleSave();
    } catch (error) {
      if (!mounted) return;
      _saveFailed = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (error is AnnotationConflict ? 'ink_conflict' : 'ink_save_failed')
                .tr(),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  Future<void> _restoreBoards(
    PdfDocument document,
    PdfViewerController controller,
  ) async {
    if (_restoreStarted) return;
    _restoreStarted = true;
    try {
      if (_companions.values.any(
        (page) =>
            page <= document.pages.length ||
            page > document.pages.length + _templates.length,
      )) {
        throw const FormatException('Missing companion board');
      }
      for (final template in _templates) {
        final board = await PdfDocument.openData(await boardPdf(template));
        if (!mounted) {
          await board.dispose();
          return;
        }
        _boards.add(board);
      }
      if (_boards.isNotEmpty) {
        document.pages = [
          ...document.pages,
          for (final board in _boards) board.pages.single,
        ];
        controller.invalidate();
      }
      final state = widget.transfer;
      if (state != null && state['zoom'] != null) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || !controller.isReady) return;
        await controller.goToPosition(
          documentOffset: Offset(
            (state['left'] as num).toDouble(),
            (state['top'] as num).toDouble(),
          ),
          zoom: (state['zoom'] as num).toDouble(),
        );
      }
    } catch (_) {
      _restoreFailed = true;
    } finally {
      if (mounted && _restoring) {
        setState(() => _restoring = false);
        if (_saved && _dirty) _changed();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final board in _boards) {
      board.dispose();
    }
    widget.returnRequest?.removeListener(_returnToMain);
    _image.dispose();
    _ink.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    if (_busy || _confirming || _ink.drawing || _closing || _moving) return;
    if (_detached) return _move();
    if (_pending != null || (_saved && widget.onSave != null && !_saveFailed)) {
      setState(() => _closing = true);
      _timer?.cancel();
      if (_pending != null) {
        try {
          await _pending;
        } catch (_) {
          // The active save reports its own failure.
        }
      }
      if (!mounted) return;
      if (_dirty && _saved && !_saveFailed) await _save();
      if (!mounted) return;
      setState(() => _closing = false);
      if (!_dirty) {
        Navigator.pop(context);
        return;
      }
    }
    _confirming = true;
    final discard = await showConfirmDialog(
      context: context,
      title: 'ink_discard_title'.tr(),
      body: (_saved ? 'ink_discard_changes' : 'ink_discard_body').tr(),
      confirmKey: 'ink_discard',
    );
    _confirming = false;
    if (discard && mounted) Navigator.pop(context);
  }

  Future<void> _addBoard(BoardTemplate template) async {
    if (!_pdf.isReady || _busy || _ink.drawing) return;
    final beside = _columns ? _currentPage : null;
    setState(() => _busy = true);
    try {
      final board = await PdfDocument.openData(await boardPdf(template));
      if (!mounted || !_pdf.isReady) {
        await board.dispose();
        return;
      }
      // pdfrx borrows the page until the editor closes.
      _boards.add(board);
      if (beside != null) {
        _companions.removeWhere((_, right) => right == beside);
        _companions[beside] = _pdf.pages.length + 1;
      }
      _pdf.document.pages = [..._pdf.pages, board.pages.single];
      _templates.add(template);
      _changed();
      _pdf.invalidate();
      await _showRow(_pdf.pages.length);
    } catch (error, stack) {
      debugPrint('Adding a board failed: $error\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('ink_board_failed'.tr())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final result = widget.isPdf
          ? await exportPdf(_pdf.pages, _ink, cancelled: () => !mounted)
          : await exportImage(widget.bytes, _ink);
      if (mounted) await widget.onExport(result);
    } catch (error, stack) {
      debugPrint('Annotation export failed: $error\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('export_failed'.tr())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _insertImage({bool paste = false}) async {
    if (_busy ||
        _moving ||
        _closing ||
        _restoring ||
        _restoreFailed ||
        _ink.drawing ||
        ModalRoute.of(context)?.isCurrent != true ||
        (widget.isPdf && !_pdf.isReady)) {
      return;
    }
    setState(() => _busy = true);
    try {
      final bytes = paste
          ? await Pasteboard.image
          : await (widget.onPickImage ?? pickImageFile)();
      if (!mounted) return;
      if (bytes == null || bytes.isEmpty) {
        if (paste) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('ink_clipboard_empty'.tr())));
        }
        return;
      }
      final image = await prepareImage(bytes);
      if (!mounted) return;
      final page = widget.isPdf ? _currentPage : 1;
      final box =
          _layers[page]?.currentContext?.findRenderObject() as RenderBox?;
      final viewport =
          _viewport.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || viewport == null || box.size.isEmpty) {
        throw StateError('Page unavailable');
      }
      Offset local(Offset p) => box.globalToLocal(viewport.localToGlobal(p));
      final visible = (Offset.zero & box.size).intersect(
        Rect.fromPoints(
          local(Offset.zero),
          local(viewport.size.bottomRight(Offset.zero)),
        ),
      );
      if (visible.isEmpty) throw StateError('Page outside viewport');
      final scale = pageWidth / box.size.width;
      final size = applyBoxFit(
        BoxFit.contain,
        image.size,
        visible.size * (scale * .6),
      ).destination;
      _ink.editImage(
        page,
        next: PlacedImage(
          image.png,
          Rect.fromCenter(
            center: visible.center * scale,
            width: size.width,
            height: size.height,
          ),
        ),
      );
      setState(() => _tool = InkTool.images);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('ink_image_failed'.tr())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _layer(int page) => Positioned.fill(
    child: Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _touchedPage = page,
      child: InkLayer(
        key: _layers.putIfAbsent(page, () => GlobalKey()),
        penOnly: _penOnly,
        document: _ink,
        page: page,
        tool: _tool,
        color: _color,
        width: _width,
      ),
    ),
  );

  Widget _viewer() {
    final navigate = _tool == InkTool.navigate;
    if (widget.isPdf) {
      return PdfViewer.data(
        widget.bytes,
        sourceName: _source,
        // Appending boards requires a stable page list and final page sizes.
        useProgressiveLoading: false,
        controller: _pdf,
        initialPageNumber: widget.initialPage,
        params: PdfViewerParams(
          onViewerReady: _restoreBoards,
          layoutPages: _columns ? _layoutColumns : null,
          sizeDelegateProvider: _columns
              ? const PdfViewerSizeDelegateProviderLegacy(
                  useAlternativeFitScaleAsMinScale: false,
                )
              : null,
          calculateCurrentPageNumber: _columns
              ? (rect, pages, _) => columnPage(rect, pages, _touchedPage)
              : null,
          pageOverlaysBuilder: (_, _, page) => [_layer(page.pageNumber)],
        ),
      );
    }
    return InteractiveViewer(
      transformationController: _image,
      maxScale: 8,
      panEnabled: navigate,
      scaleEnabled: navigate,
      child: Center(
        child: Stack(
          children: [
            Image.memory(
              widget.bytes,
              errorBuilder: (_, _, _) => Text('attachment_preview_failed'.tr()),
            ),
            _layer(1),
          ],
        ),
      ),
    );
  }

  Widget _toolButton(InkTool tool, IconData icon) => IconButton(
    tooltip: 'ink_${tool.name}'.tr(),
    icon: Icon(icon),
    isSelected: _tool == tool,
    style: _tool == tool
        ? IconButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
          )
        : null,
    onPressed: () => setState(() => _tool = tool),
  );

  Widget _toolbar() => Material(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: SafeArea(
      top: false,
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          if (widget.isPdf)
            IconButton(
              tooltip: (_columns ? 'ink_one_column' : 'ink_two_columns').tr(),
              icon: Icon(
                _columns
                    ? Icons.view_agenda_outlined
                    : Icons.view_column_outlined,
              ),
              onPressed: _toggleColumns,
            ),
          _toolButton(InkTool.navigate, Icons.pan_tool_outlined),
          _toolButton(InkTool.pen, Icons.edit_outlined),
          _toolButton(InkTool.highlighter, Icons.border_color_outlined),
          _toolButton(InkTool.eraser, Icons.auto_fix_normal_outlined),
          IconButton(
            tooltip: 'ink_pen_only'.tr(),
            isSelected: _penOnly,
            selectedIcon: const Icon(Icons.touch_app),
            icon: const Icon(Icons.touch_app_outlined),
            style: _penOnly
                ? IconButton.styleFrom(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.secondaryContainer,
                  )
                : null,
            onPressed: () => setState(() => _penOnly = !_penOnly),
          ),
          PopupMenuButton<String>(
            tooltip: 'ink_insert_image'.tr(),
            icon: const Icon(Icons.add_photo_alternate_outlined),
            onSelected: (action) => _insertImage(paste: action == 'paste'),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'file',
                child: Text('ink_insert_image'.tr()),
              ),
              PopupMenuItem(
                value: 'paste',
                child: Text('ink_paste_image'.tr()),
              ),
            ],
          ),
          _toolButton(InkTool.images, Icons.photo_size_select_large),
          PopupMenuButton<Color>(
            tooltip: 'ink_color'.tr(),
            icon: Icon(
              Icons.palette,
              color: _color,
              shadows: const [Shadow(blurRadius: 2)],
            ),
            initialValue: _color,
            onSelected: (color) => setState(() {
              if (_tool == InkTool.highlighter) {
                _marker = color;
              } else {
                _tool = InkTool.pen;
                _pen = color;
              }
            }),
            itemBuilder: (_) => [
              for (final (i, color) in _colors.indexed)
                PopupMenuItem(
                  value: color,
                  child: Row(
                    children: [
                      CircleAvatar(radius: 10, backgroundColor: color),
                      const SizedBox(width: 12),
                      Text('ink_color_$i'.tr()),
                    ],
                  ),
                ),
            ],
          ),
          PopupMenuButton<double>(
            tooltip: 'ink_width'.tr(),
            icon: const Icon(Icons.line_weight),
            initialValue: _width,
            onSelected: (width) => setState(() => _width = width),
            itemBuilder: (_) => [
              for (final width in [2.0, 4.0, 7.0, 10.0])
                PopupMenuItem(
                  value: width,
                  child: Divider(
                    thickness: width,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
            ],
          ),
          ListenableBuilder(
            listenable: _ink,
            builder: (_, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'undo'.tr(),
                  icon: const Icon(Icons.undo),
                  onPressed: _ink.canUndo ? _ink.undo : null,
                ),
                IconButton(
                  tooltip: 'ink_redo'.tr(),
                  icon: const Icon(Icons.redo),
                  onPressed: _ink.canRedo ? _ink.redo : null,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _saveButton() {
    final saving = _pending != null;
    final clean = _saved && !_dirty;
    final (label, icon) = switch ((saving, _saveFailed, clean)) {
      (true, _, _) => ('ink_saving', Icons.sync),
      (_, true, _) => ('ink_save_failed', Icons.error_outline),
      (_, _, true) => ('ink_up_to_date', Icons.done),
      _ => (_saved ? 'save' : 'ink_save_copy', Icons.save_outlined),
    };
    final enabled =
        !saving &&
        !clean &&
        !_busy &&
        !_ink.drawing &&
        !_restoring &&
        !_restoreFailed &&
        !_closing;
    return IconButton(
      tooltip: label.tr(),
      icon: Icon(icon),
      onPressed: enabled ? _save : null,
    );
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(
        LogicalKeyboardKey.keyV,
        control: true,
        includeRepeats: false,
      ): () =>
          _insertImage(paste: true),
      const SingleActivator(
        LogicalKeyboardKey.keyV,
        meta: true,
        includeRepeats: false,
      ): () =>
          _insertImage(paste: true),
    },
    child: Focus(
      autofocus: true,
      child: ListenableBuilder(
        listenable: _ink,
        builder: (_, child) => PopScope(
          canPop:
              !_moving &&
              !_detached &&
              !_busy &&
              !_closing &&
              _pending == null &&
              !_dirty &&
              !_ink.drawing,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) _leave();
          },
          child: child!,
        ),
        child: AbsorbPointer(
          absorbing: _moving,
          child: Scaffold(
            appBar: AppBar(
              title: Text('ink_annotate'.tr()),
              actions: [
                if (widget.onMove != null)
                  IconButton(
                    tooltip: (_detached ? 'ink_return' : 'ink_open_window')
                        .tr(),
                    icon: _moving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _detached
                                ? Icons.move_to_inbox_outlined
                                : Icons.open_in_new,
                          ),
                    onPressed: _busy || _moving ? null : _move,
                  ),
                if (_detached)
                  IconButton(
                    tooltip: 'ink_fullscreen'.tr(),
                    onPressed: _toggleFullScreen,
                    icon: Icon(
                      _fullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
                    ),
                  ),

                if (widget.onSave != null)
                  ListenableBuilder(
                    listenable: _ink,
                    builder: (_, _) => _saveButton(),
                  ),
                if (widget.isPdf)
                  PopupMenuButton<BoardTemplate>(
                    enabled: !_busy && !_restoring && !_restoreFailed,
                    tooltip: (_columns ? 'ink_board_beside' : 'ink_add_board')
                        .tr(),
                    icon: const Icon(Icons.post_add),
                    itemBuilder: (_) => boardOptions(),
                    onSelected: _addBoard,
                  ),
                ListenableBuilder(
                  listenable: _ink,
                  builder: (_, _) => IconButton(
                    tooltip:
                        (widget.isPdf ? 'ink_export_pdf' : 'ink_export_png')
                            .tr(),
                    icon: const Icon(Icons.download_outlined),
                    onPressed:
                        _busy ||
                            _restoring ||
                            _restoreFailed ||
                            _ink.drawing ||
                            (!_ink.hasInk && _templates.isEmpty && !_saved)
                        ? null
                        : _export,
                  ),
                ),
              ],
              bottom: _busy || _restoring
                  ? const PreferredSize(
                      preferredSize: Size.fromHeight(4),
                      child: LinearProgressIndicator(),
                    )
                  : null,
            ),
            body: _restoreFailed
                ? Center(child: Text('ink_restore_failed'.tr()))
                : AbsorbPointer(
                    absorbing: _busy || _closing || _restoring,
                    child: Column(
                      children: [
                        Expanded(
                          child: SizedBox.expand(
                            key: _viewport,
                            child: _viewer(),
                          ),
                        ),
                        _toolbar(),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}
