import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:pasteboard/pasteboard.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import '../../shared/widgets/confirm_dialog.dart';
import 'annotation_data.dart';
import 'annotation_writer.dart';
import 'board.dart';
import 'image_input.dart';
import 'ink.dart';
import 'ink_controls.dart';
import 'ink_export.dart';
import 'ink_layer.dart';
import 'ink_shapes.dart';
import 'page_columns.dart';
import 'page_preview.dart';
import 'selection.dart';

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
    this.template,
    super.key,
  });

  final Future<Uint8List?> Function()? onPickImage;

  /// The paper of a new whiteboard, which further pages continue.
  final BoardTemplate? template;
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
  // Source pages followed by board pages, indexed by stable page id.
  final _base = <PdfPage>[];
  EraserMode _eraserMode = EraserMode.split;

  /// Shown stable page ids in display order. The ink document owns the
  /// layout so page changes share its undo history.
  Map<int, int> get _companions =>
      _ink.layout?.companions ?? widget.initial?.companions ?? const {};

  /// Pdfrx numbers pages by display position. Ink is keyed by stable id.
  int _id(int display) {
    final order = _ink.layout?.order;
    if (order == null) return display;
    return order[(display - 1).clamp(0, order.length - 1)];
  }

  /// Zero when the page is removed.
  int _display(int id) {
    final order = _ink.layout?.order;
    return order == null ? id : order.indexOf(id) + 1;
  }

  // The layout currently shown by pdfrx, and a page to show after a change.
  PageLayout? _shown;
  int? _focusAfterLayout;
  final _visiblePage = ValueNotifier<int>(1);

  bool get _pagesChanged {
    final layout = _ink.layout;
    return layout != null &&
        (!layout.isIdentity(_base.length) || layout.companions.isNotEmpty);
  }

  late final _ink = widget.transfer == null
      ? InkDocument(widget.initial?.pages ?? const {})
      : InkDocument.fromWindow(widget.transfer!['ink'] as Map<String, dynamic>);
  late final _image = TransformationController();
  bool get _detached => widget.returnRequest != null;
  bool _moving = false;
  bool _fullScreen = false;
  late final _templates = [...?widget.initial?.boards];
  late bool _saved = widget.initial != null;
  // A PDF waits for its pages before ink can be placed or saved.
  late bool _restoring = widget.isPdf;
  bool _restoreStarted = false;
  bool _restoreFailed = false;
  int _lastSaved = 0;
  int get _revision => _ink.revision + _templates.length;
  bool get _dirty => _saved
      ? _revision != _lastSaved
      : _ink.hasInk || _templates.isNotEmpty || _pagesChanged;
  Timer? _timer;
  Future<void>? _pending;
  bool _saveFailed = false;
  bool _closing = false;
  final _pdf = PdfViewerController();
  late final _source = 'annotation-${identityHashCode(this)}';
  final _layers = <int, GlobalKey>{};
  final _viewport = GlobalKey();
  // Stylus mode: the pen draws, fingers pan and zoom. Kept per device.
  bool _penOnly = false;
  static const _stylusModeKey = 'annotation_stylus_mode';
  bool _stylusHinted = false;
  // Image fingers currently panning in stylus mode.
  final _touches = <int>{};

  Future<void> _loadStylusMode() async {
    try {
      final enabled =
          (await SharedPreferences.getInstance()).getBool(_stylusModeKey) ??
          false;
      if (mounted && enabled != _penOnly) setState(() => _penOnly = enabled);
    } catch (_) {
      // Preferences may be unavailable in a separate window.
    }
  }

  void _setStylusMode(bool enabled) {
    setState(() => _penOnly = enabled);
    unawaited(() async {
      try {
        await (await SharedPreferences.getInstance()).setBool(
          _stylusModeKey,
          enabled,
        );
      } catch (_) {
        // Still applies to this editor.
      }
    }());
  }

  // Large labelled controls and where they sit. Kept per device; until the
  // teacher chooses, only the separate whiteboard window uses large ones.
  bool? _largeChoice;
  ControlDock _dock = ControlDock.bottom;
  bool _controlsHidden = false;
  static const _largeKey = 'annotation_large_controls';
  static const _dockKey = 'annotation_dock';

  // Names of the colors kept in the bar, in the order they were pinned.
  List<String> _pinned = const [];
  static const _pinnedKey = 'annotation_pinned_colors';

  static List<String> _knownColors(List<Object?>? names) => [
    for (final name in names ?? const [])
      if (name is String && _colors.containsKey(name)) name,
  ];

  String? get _colorName =>
      _colors.entries.where((e) => e.value == _color).firstOrNull?.key;

  void _togglePin(String name) {
    setState(
      () => _pinned = _pinned.contains(name)
          ? [
              for (final other in _pinned)
                if (other != name) other,
            ]
          : [..._pinned, name],
    );
    if (!_detached) unawaited(_storeControls());
  }

  Future<void> _loadControls() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final large = preferences.getBool(_largeKey);
      final dock = ControlDock.values
          .asNameMap()[preferences.getString(_dockKey)];
      final pinned = _knownColors(preferences.getStringList(_pinnedKey));
      if (!mounted) return;
      setState(() {
        if (_pinned.isEmpty) _pinned = pinned;
        _largeChoice ??= large;
        _dock = dock ?? _dock;
      });
    } catch (_) {
      // Preferences may be unavailable in a separate window.
    }
  }

  void _setControls({bool? large, ControlDock? dock}) {
    setState(() {
      _largeChoice = large ?? _largeChoice;
      _dock = dock ?? _dock;
    });
    // The page area changes with the controls; keep the page in view.
    if (widget.isPdf && _pdf.isReady && !_restoring) {
      unawaited(_showRow(_currentPage));
    }
    // The main window owns the preferences file. It stores the choice once
    // the drawing returns.
    if (!_detached) unawaited(_storeControls());
  }

  Future<void> _storeControls() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (_largeChoice case final large?) {
        await preferences.setBool(_largeKey, large);
      }
      await preferences.setString(_dockKey, _dock.name);
      await preferences.setStringList(_pinnedKey, _pinned);
    } catch (_) {
      // Still applies to this editor.
    }
  }

  void _stylusDetected() {
    if (_stylusHinted || _penOnly || !mounted) return;
    _stylusHinted = true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ink_stylus_detected'.tr()),
        action: SnackBarAction(
          label: 'ink_stylus_enable'.tr(),
          onPressed: () => _setStylusMode(true),
        ),
      ),
    );
  }

  void _touchNavigate(PointerEvent event) {
    if (widget.isPdf) {
      forwardBeneathInk(event);
    } else if (_touches.add(event.pointer) && _touches.length == 1) {
      // The image viewer already tracks this pointer; let it move.
      setState(() {});
    }
  }

  void _touchEnded(PointerEvent event) {
    if (_touches.remove(event.pointer) && _touches.isEmpty && mounted) {
      setState(() {});
    }
  }

  bool _columns = false;
  late int _touchedPage = widget.initialPage;

  int get _currentPage => _columns
      ? columnPage(_pdf.visibleRect, _pdf.layout.pageLayouts, _touchedPage)
      : _pdf.pageNumber ?? 1;

  PdfPageLayout _layoutColumns(List<PdfPage> pages, PdfViewerParams params) {
    // During restore pdfrx lays out the source once before boards are loaded.
    final order = _ink.layout?.order;
    final ready = order != null && order.length == pages.length;
    return twoColumnLayout(
      [for (final page in pages) Size(page.width, page.height)],
      params.margin,
      {
        if (ready)
          for (final pair in _companions.entries)
            if (_display(pair.key) > 0 && _display(pair.value) > 0)
              _display(pair.key): _display(pair.value),
      },
    );
  }

  Future<void> _showRow(int page) async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted ||
        !_pdf.isReady ||
        page < 1 ||
        page > _pdf.layout.pageLayouts.length) {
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
  final _selection = InkSelection();
  final _inkTouches = InkTouches();

  void _setTool(InkTool tool) {
    if (tool != InkTool.select) _selection.clear();
    setState(() => _tool = tool);
  }

  /// The selected items with their page, if any still exist.
  ({int page, List<InkItem> items})? get _selected {
    final page = _selection.page;
    if (page == null) return null;
    final items = _selection.on(_ink, page);
    return items.isEmpty ? null : (page: page, items: items);
  }

  void _deleteSelection() {
    final selected = _selected;
    if (selected == null || _ink.drawing) return;
    final gone = Set<InkItem>.identity()..addAll(selected.items);
    _ink.replace(selected.page, [
      for (final item in _ink.items(selected.page))
        if (!gone.contains(item)) item,
    ]);
    _selection.clear();
  }

  /// Copies the selection slightly offset and selects the copies.
  void _duplicateSelection() {
    final selected = _selected;
    if (selected == null || _ink.drawing) return;
    final copies = [
      for (final item in selected.items) item.moved(const Offset(24, 24)),
    ];
    _ink.replace(selected.page, [..._ink.items(selected.page), ...copies]);
    _selection.select(selected.page, copies);
  }

  /// Recolors selected strokes; highlighter strokes stay translucent.
  bool _recolorSelection(Color color) {
    final selected = _selected;
    if (_tool != InkTool.select || selected == null || _ink.drawing) {
      return false;
    }
    final targets = Set<InkItem>.identity()..addAll(selected.items);
    final changed = <InkItem>[];
    final after = <InkItem>[];
    for (final item in _ink.items(selected.page)) {
      final next = item is InkStroke && targets.contains(item)
          ? item.recolored(color.withValues(alpha: item.color.a))
          : item;
      after.add(next);
      if (targets.contains(item)) changed.add(next);
    }
    _ink.replace(selected.page, after);
    _selection.select(selected.page, changed);
    return true;
  }

  // Quick colors, like rnote's palette. The highlighter uses them translucent.
  static const _colors = {
    'black': Color(0xff181818),
    'white': Color(0xffffffff),
    'red': Color(0xffc62828),
    'orange': Color(0xffef6c00),
    'yellow': Color(0xffffcd00),
    'green': Color(0xff00804a),
    'blue': Color(0xff145ac4),
    'purple': Color(0xff7b1fa2),
    'pink': Color(0xffd81b60),
  };
  static const _penWidths = [1.0, 2.0, 3.0, 5.0];
  static const _widths = [2.0, 4.0, 7.0, 10.0];
  Color _pen = _colors['red']!;
  Color _marker = _colors['yellow']!;
  double _penWidth = 2;
  double _width = 4;
  double _eraserWidth = 4;
  InkShape _shape = InkShape.line;
  double get _activeWidth => switch (_tool) {
    InkTool.pen || InkTool.shape => _penWidth,
    InkTool.eraser => _eraserWidth,
    _ => _width,
  };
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
      if (state['eraserMode'] case final String mode) {
        _eraserMode = EraserMode.values.byName(mode);
      }
      _columns = state['columns'] == true;
      _touchedPage = state['touchedPage'] as int? ?? widget.initialPage;
      _saved = state['saved'] as bool;
      _penOnly = state['penOnly'] == true;
      _largeChoice = state['large'] as bool?;
      _pinned = _knownColors(state['pinned'] as List?);
      _dock = ControlDock.values.asNameMap()[state['dock']] ?? _dock;
      if (!_detached) unawaited(_storeControls());
      _tool = inkToolByName(state['tool'] as String);
      _penWidth = (state['penWidth'] as num?)?.toDouble() ?? 2;
      _width = (state['width'] as num).toDouble();
      _shape = InkShape.values.asNameMap()[state['shape']] ?? _shape;
      _eraserWidth = (state['eraserWidth'] as num?)?.toDouble() ?? _width;
      _pen = Color(state['pen'] as int);
      _marker = Color(state['marker'] as int);
      if (state['image'] case final List matrix) {
        _image.value = Matrix4.fromList(matrix.cast<double>());
      }
    }
    _lastSaved = state?['dirty'] == true ? -1 : _revision;
    if (state == null) {
      unawaited(_loadStylusMode());
      unawaited(_loadControls());
    }
    widget.returnRequest?.addListener(_returnToMain);
    HardwareKeyboard.instance.addHandler(_onKey);
    if (_saved && _dirty && widget.onSave != null) _scheduleSave();
    _ink.addListener(_changed);
    _ink.addListener(_syncLayout);
  }

  void _returnToMain() => unawaited(_move());

  void _pageChanged(int? page) {
    if (mounted && page != null) _visiblePage.value = page;
  }

  final _focus = FocusNode(debugLabel: 'annotation editor');

  // A global handler, because other widgets (the whiteboard window's activity
  // boundary, the PDF viewer) may hold focus outside or beside this editor.
  bool _onKey(KeyEvent event) {
    if (event is KeyUpEvent || !mounted) return false;
    final keyboard = HardwareKeyboard.instance;
    final command = Platform.isMacOS
        ? keyboard.isMetaPressed && !keyboard.isControlPressed
        : keyboard.isControlPressed && !keyboard.isMetaPressed;
    // Stay out of dialogs, menus, text fields and a blanked window.
    if (keyboard.isAltPressed ||
        ModalRoute.of(context)?.isCurrent != true ||
        !_focus.canRequestFocus ||
        FocusManager.instance.primaryFocus?.context?.widget is EditableText) {
      return false;
    }
    final key = event.logicalKey;
    if (!command && !keyboard.isShiftPressed && _selected != null) {
      if (key == LogicalKeyboardKey.delete ||
          key == LogicalKeyboardKey.backspace) {
        _deleteSelection();
        return true;
      }
      if (key == LogicalKeyboardKey.escape) {
        _selection.clear();
        return true;
      }
    }
    if (!command) return false;
    if (key == LogicalKeyboardKey.keyD && _selected != null) {
      if (event is KeyDownEvent) _duplicateSelection();
      return true;
    }
    final redo =
        key == LogicalKeyboardKey.keyY ||
        (key == LogicalKeyboardKey.keyZ && keyboard.isShiftPressed);
    if (key == LogicalKeyboardKey.keyZ || redo) {
      if (_busy || _moving || _closing) return true;
      redo ? _ink.redo() : _ink.undo();
      return true;
    }
    if (key == LogicalKeyboardKey.keyV && !keyboard.isShiftPressed) {
      if (event is KeyDownEvent) unawaited(_insertImage(paste: true));
      return true;
    }
    return false;
  }

  // Outside the hand tool the image viewer ignores the wheel. Scroll and
  // Ctrl+wheel zoom like the PDF viewer instead.
  void _imageWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (event) {
      final scroll = event as PointerScrollEvent;
      final size = _viewport.currentContext?.size;
      if (size == null) return;
      final keyboard = HardwareKeyboard.instance;
      var delta = scroll.scrollDelta;
      final m = _image.value.clone();
      final current = m.getMaxScaleOnAxis();
      if (keyboard.isControlPressed || keyboard.isMetaPressed) {
        final factor =
            (current * math.pow(1.2, -(delta.dx + delta.dy) / 120)).clamp(
              .8,
              8.0,
            ) /
            current;
        final p = scroll.localPosition;
        m.setFrom(
          Matrix4.identity()
            ..translateByDouble(p.dx, p.dy, 0, 1)
            ..scaleByDouble(factor, factor, 1, 1)
            ..translateByDouble(-p.dx, -p.dy, 0, 1)
            ..multiply(m),
        );
      } else {
        if (keyboard.isShiftPressed && delta.dx == 0) {
          delta = Offset(delta.dy, 0);
        }
        m.setTranslationRaw(
          m.storage[12] - delta.dx,
          m.storage[13] - delta.dy,
          0,
        );
      }
      // Keep the image covering the viewport like the viewer's own panning.
      final scale = m.getMaxScaleOnAxis();
      double clamp(double t, double extent) {
        final limit = extent * (1 - scale);
        return t.clamp(math.min(0.0, limit), math.max(0.0, limit));
      }

      m.setTranslationRaw(
        clamp(m.storage[12], size.width),
        clamp(m.storage[13], size.height),
        0,
      );
      _image.value = m;
    });
  }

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
        'eraserMode': _eraserMode.name,
        'touchedPage': _touchedPage,
        'saved': _saved,
        'dirty': _dirty,
        'tool': _tool.name,
        'penOnly': _penOnly,
        'large': ?_largeChoice,
        'dock': _dock.name,
        'pinned': _pinned,
        'template': ?_paper?.name,
        'width': _width,
        'eraserWidth': _eraserWidth,
        'shape': _shape.name,
        'penWidth': _penWidth,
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('ink_window_failed'.tr())));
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
      order: _ink.layout == null
          ? null
          : AnnotationData.normalizeOrder(_ink.layout!.order, _base.length),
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('ink_saved'.tr())));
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
      final sources = document.pages.length;
      _base.addAll(document.pages);
      for (final template in _templates) {
        final board = await PdfDocument.openData(await boardPdf(template));
        if (!mounted) {
          await board.dispose();
          return;
        }
        _boards.add(board);
        _base.add(board.pages.single);
      }
      // A window transfer brings its layout along with the undo history.
      if (_ink.layout == null) {
        final initial = widget.initial;
        _ink.initLayout(
          PageLayout(
            order: List.unmodifiable(
              initial?.order ?? [for (var i = 1; i <= _base.length; i++) i],
            ),
            companions: Map.unmodifiable(initial?.companions ?? const {}),
          ),
        );
      }
      final layout = _ink.layout!;
      if (layout.order.any((id) => id > _base.length) ||
          layout.companions.values.any(
            (id) => id <= sources || id > _base.length,
          )) {
        throw const FormatException('Page layout does not match');
      }
      _syncLayout();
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
    HardwareKeyboard.instance.removeHandler(_onKey);
    _focus.dispose();
    _selection.dispose();
    _visiblePage.dispose();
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

  /// Shows the ink document's layout in pdfrx, also after undo and redo,
  /// keeping the page in view where possible.
  void _syncLayout() {
    final layout = _ink.layout;
    if (layout == null ||
        identical(layout, _shown) ||
        !_pdf.isReady ||
        _base.isEmpty) {
      return;
    }
    final previous = _shown;
    final focus =
        _focusAfterLayout ??
        (previous == null
            ? null
            : previous.order[(_currentPage - 1).clamp(
                0,
                previous.order.length - 1,
              )]);
    _focusAfterLayout = null;
    _shown = layout;
    if (previous == null &&
        layout.isIdentity(_base.length) &&
        _boards.isEmpty) {
      return;
    }
    _pdf.document.pages = [for (final id in layout.order) _base[id - 1]];
    _pdf.invalidate();
    if (mounted) setState(() {});
    if (previous == null || focus == null) return;
    // A removed page falls back to the page now at its position.
    final target = _display(focus);
    final oldPosition = previous.order.indexOf(focus) + 1;
    unawaited(
      _showRow(target > 0 ? target : oldPosition.clamp(1, layout.order.length)),
    );
  }

  bool get _canEditPages =>
      widget.isPdf &&
      _pdf.isReady &&
      _ink.layout != null &&
      !_busy &&
      !_ink.drawing &&
      !_restoring &&
      !_restoreFailed;

  /// Moves the current page one place earlier or later.
  void _movePage(int step) {
    if (!_canEditPages) return;
    final layout = _ink.layout!;
    final id = _id(_currentPage);
    final order = [...layout.order];
    final from = order.indexOf(id);
    final to = from + step;
    if (from < 0 || to < 0 || to >= order.length) return;
    order
      ..removeAt(from)
      ..insert(to, id);
    _focusAfterLayout = id;
    _ink.changeLayout(layout.copyWith(order: order));
  }

  /// Hides the current page in this copy. The original file is unchanged
  /// and undo brings the page back with its ink.
  void _removePage() {
    if (!_canEditPages) return;
    final layout = _ink.layout!;
    if (layout.order.length < 2) return;
    final id = _id(_currentPage);
    _ink.changeLayout(
      layout.copyWith(
        order: [...layout.order]..remove(id),
        companions: {
          for (final pair in layout.companions.entries)
            if (pair.key != id && pair.value != id) pair.key: pair.value,
        },
      ),
    );
  }

  void _clearPage() {
    if (_busy || _ink.drawing || _restoring) return;
    final page = widget.isPdf ? _id(_currentPage) : 1;
    if (_ink.items(page).isEmpty) return;
    _selection.clear();
    _ink.replace(page, const []);
  }

  /// Previous or next page; in two columns the previous or next row.
  void _stepPage(int step) {
    if (!_pdf.isReady || _restoring) return;
    final rects = _pdf.layout.pageLayouts;
    final current = _currentPage;
    if (!_columns) {
      unawaited(_showRow((current + step).clamp(1, rects.length)));
      return;
    }
    final tops = {for (final rect in rects) rect.top}.toList()..sort();
    final row = tops.indexOf(rects[current - 1].top) + step;
    if (row < 0 || row >= tops.length) return;
    final page = rects.indexWhere((rect) => rect.top == tops[row]) + 1;
    unawaited(_showRow(page));
  }

  /// Zooms so the current page, or row in two columns, fills the width.
  Future<void> _fitWidth() async {
    if (!_pdf.isReady || _restoring) return;
    final rects = _pdf.layout.pageLayouts;
    final page = _currentPage;
    final rect = _columns ? columnRow(rects, page) : rects[page - 1];
    const margin = 8.0;
    final zoom = _pdf.viewSize.width / (rect.width + 2 * margin);
    final top = _pdf.visibleRect.top.clamp(rect.top - margin, rect.bottom);
    await _pdf.goToPosition(
      documentOffset: Offset(rect.left - margin, top),
      zoom: zoom,
    );
  }

  /// Pictures of all pages, easy to hit on a classroom board.
  Future<void> _choosePage() async {
    if (!_pdf.isReady || _restoring) return;
    final pages = _pdf.pages;
    final page = await choosePagePreview(
      context,
      pages: [
        for (final (index, page) in pages.indexed) (page, _id(index + 1)),
      ],
      ink: _ink,
      current: _currentPage,
      title: 'ink_go_to_page'.tr(),
      cancel: 'cancel'.tr(),
    );
    if (page != null) await _showRow(page);
  }

  BoardTemplate? get _paper =>
      widget.template ??
      BoardTemplate.values.asNameMap()[widget.transfer?['template']];

  final _newPageMenu = MenuController();

  /// Offers the papers for a page after the current one. The paper used last
  /// is highlighted.
  Widget _newPageButton() {
    final last = _templates.lastOrNull ?? _paper;
    return _menuButton(
      controller: _newPageMenu,
      tooltip: 'ink_new_page'.tr(),
      icon: Icons.note_add_outlined,
      enabled: _canEditPages,
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: SizedBox(
            width: 272,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final template in BoardTemplate.values)
                  BoardCard(
                    template: template,
                    selected: template == last,
                    onTap: () {
                      _newPageMenu.close();
                      _addBoard(template);
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Inserts a board after the current page, or in two columns optionally
  /// beside it.
  Future<void> _addBoard(BoardTemplate template, {bool beside = false}) async {
    if (!_pdf.isReady || _busy || _ink.drawing) return;
    final current = _currentPage;
    setState(() => _busy = true);
    try {
      final board = await PdfDocument.openData(await boardPdf(template));
      if (!mounted || !_pdf.isReady) {
        await board.dispose();
        return;
      }
      // pdfrx borrows the page until the editor closes. Undo hides the
      // board again; its template stays so page ids remain stable.
      final layout = _ink.layout!;
      final order = [...layout.order];
      final companions = {...layout.companions};
      _boards.add(board);
      _base.add(board.pages.single);
      _templates.add(template);
      final id = _base.length;
      final left = _id(current);
      if (beside) {
        companions.removeWhere((_, right) => right == left);
        companions[left] = id;
      }
      // Beside boards follow their page when switching back to one column.
      order.insert(order.indexOf(left) + 1, id);
      _focusAfterLayout = id;
      _ink.changeLayout(layout.copyWith(order: order, companions: companions));
    } catch (error, stack) {
      debugPrint('Adding a board failed: $error\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('ink_board_failed'.tr())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final result = widget.isPdf
          ? await exportPdf(
              _pdf.pages,
              _ink,
              cancelled: () => !mounted,
              ids: [for (var i = 1; i <= _pdf.pages.length; i++) _id(i)],
            )
          : await exportImage(widget.bytes, _ink);
      if (mounted) await widget.onExport(result);
    } catch (error, stack) {
      debugPrint('Annotation export failed: $error\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('export_failed'.tr())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Image data, or an image file copied in a file manager.
  Future<Uint8List?> _clipboardImage() async {
    try {
      final image = await Pasteboard.image;
      if (image != null && image.isNotEmpty) return image;
    } catch (_) {
      // Some platforms report a missing image as an error.
    }
    for (final path in await Pasteboard.files()) {
      final file = File(path);
      if (RegExp(
            r'\.(png|jpe?g|webp|gif|bmp)$',
            caseSensitive: false,
          ).hasMatch(path) &&
          await file.exists()) {
        return file.readAsBytes();
      }
    }
    return null;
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
          ? await _clipboardImage()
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
      final page = widget.isPdf ? _id(_currentPage) : 1;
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
      final placed = PlacedImage(
        image.png,
        Rect.fromCenter(
          center: visible.center * scale,
          width: size.width,
          height: size.height,
        ),
      );
      _ink.editImage(page, next: placed);
      // Ready to move or resize right away.
      _setTool(InkTool.select);
      _selection.select(page, [placed]);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('ink_image_failed'.tr())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _layer(int display) {
    final page = widget.isPdf ? _id(display) : 1;
    return Positioned.fill(
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _touchedPage = display,
        child: InkLayer(
          key: _layers.putIfAbsent(page, () => GlobalKey()),
          penOnly: _penOnly,
          eraserMode: _eraserMode,
          shape: _shape,
          onWheel: widget.isPdf ? _pdf.handlePointerSignalEvent : null,
          onTouch: _touchNavigate,
          onStylus: _stylusDetected,
          selection: _selection,
          touches: _inkTouches,
          document: _ink,
          page: page,
          tool: _tool,
          color: _color,
          width: _activeWidth,
        ),
      ),
    );
  }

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
          onPageChanged: _pageChanged,
          pageOverlaysBuilder: (_, _, page) => [_layer(page.pageNumber)],
        ),
      );
    }
    final fingers = navigate || _touches.isNotEmpty;
    return Listener(
      onPointerSignal: navigate ? null : _imageWheel,
      onPointerUp: _touchEnded,
      onPointerCancel: _touchEnded,
      onPointerPanZoomEnd: _touchEnded,
      child: InteractiveViewer(
        transformationController: _image,
        maxScale: 8,
        panEnabled: fingers,
        scaleEnabled: fingers,
        child: Center(
          child: Stack(
            children: [
              Image.memory(
                widget.bytes,
                errorBuilder: (_, _, _) =>
                    Text('attachment_preview_failed'.tr()),
              ),
              _layer(1),
            ],
          ),
        ),
      ),
    );
  }

  /// Whether the controls are large, given the width of the editor. A phone
  /// has no room for them.
  bool _isLarge(double width) =>
      width >= _phoneWidth && (_largeChoice ?? _detached);
  static const _phoneWidth = 560.0;

  // Whether the settings of the current tool are open above its button.
  bool _popup = false;

  void _closePopup() {
    if (_popup) setState(() => _popup = false);
  }

  /// Picks a tool and opens its settings. Pressing it again closes them.
  void _pressTool(InkTool tool) {
    final open = tool != _tool || !_popup;
    _setTool(tool);
    setState(() => _popup = open);
  }

  Widget _toolButton(InkTool tool) => ControlButton(
    tooltip: (tool == InkTool.eraser ? 'ink_eraser' : 'ink_${tool.name}').tr(),
    icon: switch (tool) {
      InkTool.navigate => const Icon(Icons.pan_tool_outlined),
      InkTool.pen => const Icon(Icons.edit_outlined),
      InkTool.highlighter => const Icon(Icons.brush_outlined),
      InkTool.shape => _shapeIcon(_shape),
      InkTool.eraser => _EraserIcon(
        wholeStrokes: _eraserMode == EraserMode.stroke,
      ),
      InkTool.select => const Icon(Icons.highlight_alt),
      InkTool.space => const Icon(Icons.height),
      InkTool.laser => const Icon(Icons.flare),
    },
    accent: switch (tool) {
      InkTool.pen || InkTool.shape => _pen,
      InkTool.highlighter => _marker,
      _ => null,
    },
    selected: _tool == tool,
    onPressed: () => _pressTool(tool),
  );

  /// Page actions. All of them can be undone.
  List<Widget> _pageMenuItems() {
    final ready = _canEditPages;
    Widget templates({required bool beside}) => SubmenuButton(
      leadingIcon: Icon(beside ? Icons.view_column_outlined : Icons.post_add),
      menuChildren: [
        for (final template in BoardTemplate.values)
          MenuItemButton(
            leadingIcon: BoardPreview(template, width: 64),
            onPressed: () => _addBoard(template, beside: beside),
            child: Text('ink_${template.name}'.tr()),
          ),
      ],
      child: Text((beside ? 'ink_board_beside' : 'ink_insert_after').tr()),
    );
    final count = _ink.layout?.order.length ?? 1;
    final position = widget.isPdf && _pdf.isReady ? _currentPage : 1;
    return [
      if (widget.isPdf) ...[
        if (ready) templates(beside: false),
        if (ready && _columns) templates(beside: true),
        MenuItemButton(
          leadingIcon: const Icon(Icons.arrow_upward),
          onPressed: ready && position > 1 ? () => _movePage(-1) : null,
          child: Text('ink_page_earlier'.tr()),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.arrow_downward),
          onPressed: ready && position < count ? () => _movePage(1) : null,
          child: Text('ink_page_later'.tr()),
        ),
        const Divider(height: 1),
      ],
      MenuItemButton(
        leadingIcon: const Icon(Icons.layers_clear_outlined),
        onPressed: _clearPage,
        child: Text('ink_clear_page'.tr()),
      ),
      if (widget.isPdf)
        MenuItemButton(
          leadingIcon: const Icon(Icons.delete_outline),
          onPressed: ready && count > 1 ? _removePage : null,
          child: Text('ink_remove_page'.tr()),
        ),
    ];
  }

  Widget _menuButton({
    MenuController? controller,
    bool enabled = true,
    required String tooltip,
    required IconData icon,
    required List<Widget> children,
  }) => MenuAnchor(
    controller: controller,
    menuChildren: children,
    builder: (context, controller, _) => ControlButton(
      tooltip: tooltip,
      icon: Icon(icon),
      selected: controller.isOpen,
      onPressed: !enabled || _restoring || _restoreFailed
          ? null
          : () => controller.isOpen ? controller.close() : controller.open(),
    ),
  );

  /// Everything needed less often, spelled out: a board shows no tooltips.
  Widget _moreButton({
    required bool large,
    required bool phone,
    required ControlDock current,
    required List<InkTool> tools,
  }) {
    Widget toggle(String key, IconData icon, bool value, VoidCallback change) =>
        MenuItemButton(
          leadingIcon: Icon(icon),
          trailingIcon: value ? const Icon(Icons.check) : null,
          onPressed: change,
          child: Text(key.tr()),
        );
    return _menuButton(
      tooltip: 'more'.tr(),
      icon: Icons.more_horiz,
      children: [
        if (!tools.contains(InkTool.laser)) ...[
          toggle(
            'ink_menu_laser',
            Icons.flare,
            _tool == InkTool.laser,
            () => _setTool(InkTool.laser),
          ),
          toggle(
            'ink_menu_space',
            Icons.height,
            _tool == InkTool.space,
            () => _setTool(InkTool.space),
          ),
        ],
        MenuItemButton(
          leadingIcon: const Icon(Icons.add_photo_alternate_outlined),
          onPressed: _insertImage,
          child: Text('ink_insert_image'.tr()),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.content_paste),
          onPressed: () => _insertImage(paste: true),
          child: Text('ink_menu_paste'.tr()),
        ),
        const Divider(height: 1),
        if (widget.isPdf) ...[
          MenuItemButton(
            leadingIcon: const Icon(Icons.fit_screen_outlined),
            onPressed: _fitWidth,
            child: Text('ink_fit_width'.tr()),
          ),
          toggle(
            'ink_two_columns',
            Icons.view_column_outlined,
            _columns,
            _toggleColumns,
          ),
        ],
        toggle(
          'ink_menu_pen_only',
          Icons.draw_outlined,
          _penOnly,
          () => _setStylusMode(!_penOnly),
        ),
        const Divider(height: 1),
        if (!phone) ...[
          toggle(
            'ink_large_controls',
            Icons.touch_app_outlined,
            large,
            () => _setControls(large: !large),
          ),
          for (final (dock, icon) in const [
            (ControlDock.left, Icons.align_horizontal_left),
            (ControlDock.bottom, Icons.align_vertical_bottom),
            (ControlDock.right, Icons.align_horizontal_right),
          ])
            toggle(
              'ink_dock_${dock.name}',
              icon,
              current == dock,
              () => _setControls(dock: dock),
            ),
        ],
        MenuItemButton(
          leadingIcon: const Icon(Icons.visibility_off_outlined),
          onPressed: () => setState(() => _controlsHidden = true),
          child: Text('ink_hide_controls'.tr()),
        ),
      ],
    );
  }

  /// Previous and next page around the page number.
  List<Widget> _pageControls(Axis axis) => [
    ControlButton(
      tooltip: 'ink_previous_page'.tr(),
      icon: const Icon(Icons.keyboard_arrow_up),
      onPressed: () => _stepPage(-1),
    ),
    ValueListenableBuilder(
      valueListenable: _visiblePage,
      builder: (context, _, _) {
        final metrics = ControlScope.of(context);
        return SizedBox(
          width: axis == Axis.vertical ? metrics.extent : _pageNumberWidth,
          height: axis == Axis.vertical
              ? _pageNumberExtent
              : metrics.extent - 4,
          child: Tooltip(
            message: 'ink_go_to_page'.tr(),
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _choosePage,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _pdf.isReady && !_restoring
                      ? '${_currentPage.clamp(1, _pdf.pages.length)} / '
                            '${_pdf.pages.length}'
                      : '–',
                ),
              ),
            ),
          ),
        );
      },
    ),
    ControlButton(
      tooltip: 'ink_next_page'.tr(),
      icon: const Icon(Icons.keyboard_arrow_down),
      onPressed: () => _stepPage(1),
    ),
  ];
  static const _pageNumberExtent = 40.0;
  static const _pageNumberWidth = 56.0;

  void _pickColor(Color color) {
    if (_recolorSelection(color)) {
      setState(() => _pen = color);
      return;
    }
    if (_tool != InkTool.highlighter) _selection.clear();
    setState(() {
      if (_tool == InkTool.highlighter) {
        _marker = color;
      } else {
        if (_tool != InkTool.shape) _tool = InkTool.pen;
        _pen = color;
      }
    });
  }

  /// Whether the current tool draws with the current color.
  bool get _drawsColor => switch (_tool) {
    InkTool.pen || InkTool.highlighter || InkTool.shape => true,
    _ => false,
  };

  /// Keeps the current color in the bar, or takes it out again.
  Widget _pinButton() {
    final name = _colorName;
    final pinned = _pinned.contains(name);
    return ControlButton(
      tooltip: (pinned ? 'ink_unpin_color' : 'ink_pin_color').tr(),
      icon: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined),
      selected: pinned,
      onPressed: name == null ? null : () => _togglePin(name),
    );
  }

  /// A color in the settings, or [pinned] to the bar.
  Widget _colorButton(String name, {bool pinned = false}) {
    final color = _colors[name]!;
    return ControlButton(
      tooltip: 'ink_color_$name'.tr(),
      icon: ColorDot(color, selected: _drawsColor && color == _color),
      onPressed: () {
        if (pinned) _closePopup();
        _pickColor(color);
      },
    );
  }

  List<Widget> _widthControls() {
    final scheme = Theme.of(context).colorScheme;
    final value = _activeWidth;
    final presets = _tool == InkTool.pen || _tool == InkTool.shape
        ? _penWidths
        : _widths;
    // Preview dots in the ink color, unless it would vanish on the panel.
    final ink = _tool == InkTool.eraser || _color.computeLuminance() > .8
        ? scheme.onSurfaceVariant
        : _color;
    void set(double width) => setState(() {
      switch (_tool) {
        case InkTool.pen || InkTool.shape:
          _penWidth = width;
        case InkTool.eraser:
          _eraserWidth = width;
        default:
          _width = width;
      }
    });
    return [
      ControlButton(
        tooltip: 'ink_width_less'.tr(),
        icon: const Icon(Icons.remove),
        onPressed: value > 1 ? () => set(value - 1) : null,
      ),
      for (final preset in presets)
        ControlButton(
          tooltip: '${'ink_width'.tr()} ${preset.toStringAsFixed(0)}',
          selected: value == preset,
          onPressed: () => set(preset),
          icon: Container(
            width: 5 + preset * 1.7,
            height: 5 + preset * 1.7,
            decoration: BoxDecoration(shape: BoxShape.circle, color: ink),
          ),
        ),
      ControlButton(
        tooltip: 'ink_width_more'.tr(),
        icon: const Icon(Icons.add),
        onPressed: value < 20 ? () => set(value + 1) : null,
      ),
    ];
  }

  Widget _shapeIcon(InkShape shape) => switch (shape) {
    InkShape.line => Transform.rotate(
      angle: -math.pi / 4,
      child: const Icon(Icons.horizontal_rule),
    ),
    InkShape.arrow => const Icon(Icons.north_east),
    InkShape.rectangle => const Icon(Icons.rectangle_outlined),
    InkShape.ellipse => const Icon(Icons.circle_outlined),
  };

  /// The settings of the current tool, or null when it has none to show.
  Widget? _toolSettings() {
    final names = _colors.keys.toList();
    final colors = [
      names.take(5).map(_colorButton).toList(),
      [...names.skip(5).map(_colorButton), if (_drawsColor) _pinButton()],
    ];
    final List<List<Widget>> rows;
    switch (_tool) {
      case InkTool.navigate || InkTool.space || InkTool.laser:
        return null;
      case InkTool.pen || InkTool.highlighter:
        rows = [...colors, _widthControls()];
      case InkTool.shape:
        rows = [
          [
            for (final shape in InkShape.values)
              ControlButton(
                tooltip: 'ink_shape_${shape.name}'.tr(),
                icon: _shapeIcon(shape),
                selected: _shape == shape,
                onPressed: () => setState(() => _shape = shape),
              ),
          ],
          ...colors,
          _widthControls(),
        ];
      case InkTool.eraser:
        rows = [
          [
            for (final mode in EraserMode.values)
              ControlButton(
                tooltip: 'ink_eraser_${mode.name}'.tr(),
                icon: _EraserIcon(wholeStrokes: mode == EraserMode.stroke),
                selected: _eraserMode == mode,
                onPressed: () => setState(() => _eraserMode = mode),
              ),
            ControlButton(
              tooltip: 'ink_clear_page'.tr(),
              icon: const Icon(Icons.layers_clear_outlined),
              onPressed: _clearPage,
            ),
          ],
          _widthControls(),
        ];
      case InkTool.select:
        final selected = _selected;
        if (selected == null) return null;
        rows = [
          [
            ControlButton(
              tooltip: 'ink_delete_selection'.tr(),
              icon: const Icon(Icons.delete_outline),
              onPressed: _deleteSelection,
            ),
            ControlButton(
              tooltip: 'ink_duplicate_selection'.tr(),
              icon: const Icon(Icons.copy_all_outlined),
              onPressed: _duplicateSelection,
            ),
          ],
          if (selected.items.any((item) => item is InkStroke)) ...colors,
        ];
    }
    return ControlPanel(
      child: SingleChildScrollView(
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in rows)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: row,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The tools on one side, then undo, pages and menus on the other. It
  /// takes two rows when the window is too narrow for one.
  Widget _toolbar(
    ControlDock dock, {
    required List<InkTool> tools,
    required List<String> pinned,
    required bool twoRows,
    required bool large,
    required bool phone,
  }) {
    final axis = dock == ControlDock.bottom ? Axis.horizontal : Axis.vertical;
    final divider = ControlDivider(axis: axis);
    return ListenableBuilder(
      listenable: _ink,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final side = BorderSide(color: scheme.outlineVariant);
        final history = [
          ControlButton(
            tooltip: 'undo'.tr(),
            icon: const Icon(Icons.undo),
            onPressed: _ink.canUndo ? _ink.undo : null,
          ),
          ControlButton(
            tooltip: 'ink_redo'.tr(),
            icon: const Icon(Icons.redo),
            onPressed: _ink.canRedo ? _ink.redo : null,
          ),
        ];
        final pages = widget.isPdf ? _pageControls(axis) : const <Widget>[];
        final menus = [
          if (widget.isPdf) _newPageButton(),
          _menuButton(
            tooltip: 'ink_pages'.tr(),
            icon: Icons.auto_stories_outlined,
            children: _pageMenuItems(),
          ),
          _moreButton(large: large, phone: phone, current: dock, tools: tools),
        ];
        final drawing = [for (final tool in tools) _toolButton(tool)];
        final colors = [
          for (final name in pinned) _colorButton(name, pinned: true),
        ];
        return Material(
          color: scheme.surfaceContainer,
          shape: switch (dock) {
            ControlDock.bottom => Border(top: side),
            ControlDock.left => Border(right: side),
            ControlDock.right => Border(left: side),
          },
          child: Padding(
            padding: const EdgeInsets.all(ControlMetrics.padding),
            child: twoRows
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(children: [...drawing, const Spacer(), ...history]),
                      Row(
                        children: [
                          ...pages,
                          const Spacer(),
                          ...colors,
                          if (colors.isNotEmpty) const Spacer(),
                          ...menus,
                        ],
                      ),
                    ],
                  )
                : Flex(
                    direction: axis,
                    children: [
                      ...drawing,
                      if (colors.isNotEmpty) divider,
                      ...colors,
                      const Spacer(),
                      ...history,
                      divider,
                      ...pages,
                      if (pages.isNotEmpty) divider,
                      ...menus,
                    ],
                  ),
          ),
        );
      },
    );
  }

  /// Menus follow the size of the controls they open from.
  Widget _themed({required bool large, required Widget child}) {
    if (!large) return child;
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(240, 52)),
      iconSize: WidgetStatePropertyAll(24),
    );
    return Theme(
      data: Theme.of(context)
          .copyWith(menuButtonTheme: const MenuButtonThemeData(style: style)),
      child: child,
    );
  }

  /// The page with the bar along one edge. The bar never covers the page.
  Widget _workspace(BuildContext context, BoxConstraints constraints) {
    const padding = 2 * ControlMetrics.padding;
    final phone = constraints.maxWidth < _phoneWidth;
    final large = _isLarge(constraints.maxWidth);
    final wanted = large ? ControlMetrics.large : ControlMetrics.normal;
    // The narrowest phones keep the least used tools in the menu.
    final tools = [
      InkTool.navigate,
      InkTool.pen,
      InkTool.highlighter,
      InkTool.shape,
      InkTool.eraser,
      InkTool.select,
      if (constraints.maxWidth >= 10 * wanted.extent + padding) ...[
        InkTool.space,
        InkTool.laser,
      ],
    ];
    final buttons = tools.length + 2 + (widget.isPdf ? 5 : 2);
    double fixed(double pageNumber) =>
        padding +
        2 * ControlDivider.extent +
        (widget.isPdf ? pageNumber : 0) +
        ControlMetrics.gap;
    // At a side, the document actions stay clear above the bar.
    double sideTop(ControlDock dock) => dock == ControlDock.right || !_detached
        ? wanted.extent + padding + 2 + 2 * ControlMetrics.gap
        : 0;
    final sideSpace =
        (constraints.maxHeight - sideTop(_dock) - fixed(_pageNumberExtent)) /
        buttons;
    final dock = phone || sideSpace < 40 ? ControlDock.bottom : _dock;
    final side = dock != ControlDock.bottom;
    // Pinned colors take part in one row, or move to the second.
    final rowSpace =
        (constraints.maxWidth -
            fixed(_pageNumberWidth) -
            (_pinned.isEmpty ? 0 : ControlDivider.extent)) /
        (buttons + _pinned.length);
    final twoRows = !side && rowSpace < 40;
    final metrics = ControlMetrics(
      math
          .min(
            wanted.extent,
            side
                ? sideSpace
                : twoRows
                ? (constraints.maxWidth - padding) / (tools.length + 2)
                : rowSpace,
          )
          .floorToDouble(),
    );
    final top = side ? sideTop(dock) : 0.0;
    // Show as many of them as fit.
    final spare = side
        ? constraints.maxHeight -
              top -
              fixed(_pageNumberExtent) -
              ControlDivider.extent -
              buttons * metrics.extent
        : twoRows
        ? constraints.maxWidth -
              padding -
              (widget.isPdf ? _pageNumberWidth : 0) -
              (widget.isPdf ? 5 : 2) * metrics.extent
        : double.infinity;
    final pinned = _pinned
        .take(
          spare.isInfinite
              ? _pinned.length
              : math.max(0, spare ~/ metrics.extent),
        )
        .toList();

    final area = Stack(
      children: [
        Positioned.fill(
          // Drawing goes on right away and puts the settings aside.
          child: Listener(
            onPointerDown: (_) => _closePopup(),
            child: SizedBox.expand(key: _viewport, child: _viewer()),
          ),
        ),
        if (_controlsHidden)
          Positioned(
            right: ControlMetrics.gap,
            bottom: ControlMetrics.gap,
            child: ControlPanel(
              child: ControlButton(
                tooltip: 'ink_show_controls'.tr(),
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => setState(() => _controlsHidden = false),
              ),
            ),
          )
        else if (_popup || _tool == InkTool.select)
          Positioned.fill(
            child: ListenableBuilder(
              listenable: Listenable.merge([_selection, _ink]),
              builder: (_, _) {
                final settings = _ink.drawing ? null : _toolSettings();
                if (settings == null) return const SizedBox.shrink();
                return CustomSingleChildLayout(
                  delegate: ToolPopupLayout(
                    dock: dock,
                    anchor:
                        top +
                        ControlMetrics.padding +
                        metrics.extent * (tools.indexOf(_tool) + .5),
                  ),
                  child: settings,
                );
              },
            ),
          ),
      ],
    );
    final bar = _controlsHidden
        ? null
        : Padding(
            padding: EdgeInsets.only(top: top),
            child: _toolbar(
              dock,
              tools: tools,
              pinned: pinned,
              twoRows: twoRows,
              large: large,
              phone: phone,
            ),
          );
    return ControlScope(
      metrics: metrics,
      child: _themed(
        large: large,
        child: Flex(
          direction: side ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (dock == ControlDock.left) ?bar,
            Expanded(key: _areaKey, child: area),
            if (dock != ControlDock.left) ?bar,
          ],
        ),
      ),
    );
  }

  // Keeps the viewer alive when the bar moves to another edge.
  final _areaKey = GlobalKey();

  /// Back, window, save and export in the upper corners.
  Widget _documentActions(BuildContext context, BoxConstraints constraints) {
    final large = _isLarge(constraints.maxWidth);
    return Padding(
      padding: const EdgeInsets.all(ControlMetrics.gap),
      child: ControlScope(
        metrics: large ? ControlMetrics.large : ControlMetrics.normal,
        child: Stack(
          children: [
            if (!_detached)
              Align(
                alignment: Alignment.topLeft,
                child: ControlPanel(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ControlButton(
                        tooltip: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        icon: const BackButtonIcon(),
                        onPressed: () => Navigator.maybePop(context),
                      ),
                    ],
                  ),
                ),
              ),
            Align(
              alignment: Alignment.topRight,
              child: ControlPanel(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.onMove != null)
                      ControlButton(
                        tooltip: (_detached ? 'ink_return' : 'ink_open_window')
                            .tr(),
                        icon: _moving
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                _detached
                                    ? Icons.move_to_inbox_outlined
                                    : Icons.open_in_new,
                              ),
                        onPressed: _busy || _moving ? null : _move,
                      ),
                    if (_detached)
                      ControlButton(
                        tooltip: 'ink_fullscreen'.tr(),
                        onPressed: _toggleFullScreen,
                        icon: Icon(
                          _fullScreen
                              ? Icons.fullscreen_exit
                              : Icons.fullscreen,
                        ),
                      ),
                    if (widget.onSave != null)
                      ListenableBuilder(
                        listenable: _ink,
                        builder: (_, _) => _saveButton(),
                      ),
                    ListenableBuilder(
                      listenable: _ink,
                      builder: (_, _) => ControlButton(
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
    return ControlButton(
      tooltip: label.tr(),
      icon: Icon(icon),
      onPressed: enabled ? _save : null,
    );
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _focus,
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
          body: Stack(
            children: [
              Positioned.fill(
                child: _restoreFailed
                    ? Center(child: Text('ink_restore_failed'.tr()))
                    : AbsorbPointer(
                        absorbing: _busy || _closing || _restoring,
                        child: SafeArea(
                          child: LayoutBuilder(builder: _workspace),
                        ),
                      ),
              ),
              // Instead of an app bar: the page uses the full height.
              if (_busy || _restoring)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(minHeight: 3),
                ),
              if (!_controlsHidden || _restoreFailed)
                SafeArea(child: LayoutBuilder(builder: _documentActions)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Material Icons has no eraser. Whole-stroke mode adds the removed line.
class _EraserIcon extends StatelessWidget {
  const _EraserIcon({required this.wholeStrokes});
  final bool wholeStrokes;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 24),
      painter: _EraserPainter(theme.color ?? Colors.black, wholeStrokes),
    );
  }
}

class _EraserPainter extends CustomPainter {
  _EraserPainter(this.color, this.wholeStrokes);
  final Color color;
  final bool wholeStrokes;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 24;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * u
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.translate(12 * u, 10.5 * u);
    canvas.rotate(-0.7854);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 16 * u, height: 8 * u),
        Radius.circular(1.5 * u),
      ),
      line,
    );
    // The rubber tip.
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(-8 * u, -4 * u, -2 * u, 4 * u),
        topLeft: Radius.circular(1.5 * u),
        bottomLeft: Radius.circular(1.5 * u),
      ),
      Paint()..color = color,
    );
    canvas.restore();
    canvas.drawLine(
      Offset(wholeStrokes ? 3 * u : 9 * u, 20.5 * u),
      Offset(21 * u, 20.5 * u),
      line,
    );
  }

  @override
  bool shouldRepaint(_EraserPainter old) =>
      old.color != color || old.wholeStrokes != wholeStrokes;
}
