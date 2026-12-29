import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../core/providers/app_providers.dart';
import '../../shared/theme/app_ui.dart';
import '../attachments/attachment_providers.dart';
import 'material_providers.dart';
import 'material_repository.dart';
import 'material_settings_section.dart';
import 'teaching_unit.dart';

/// Takes documents and links of a unit over into the lessons on [date].
Future<void> showUnitImportSheet(
  BuildContext context, {
  required int groupId,
  required DateTime date,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => FractionallySizedBox(
    heightFactor: 0.9,
    child: UnitImportSheet(groupId: groupId, date: date),
  ),
);

class UnitImportSheet extends ConsumerStatefulWidget {
  const UnitImportSheet({required this.groupId, required this.date, super.key});

  final int groupId;
  final DateTime date;

  @override
  ConsumerState<UnitImportSheet> createState() => _UnitImportSheetState();
}

class _UnitImportSheetState extends ConsumerState<UnitImportSheet> {
  final _search = TextEditingController();
  String? _unitPath;

  @override
  void initState() {
    super.initState();
    _suggestLastFolder();
  }

  /// Starts in the folder the group's last unit came from: the next lesson
  /// usually continues the same series.
  Future<void> _suggestLastFolder() async {
    final library = ref.read(selectedDatabasePathProvider);
    if (library == null) return;
    final last = await ref
        .read(materialSettingsStoreProvider)
        .lastUnit(library, widget.groupId);
    if (last == null || !mounted || _search.text.isNotEmpty) return;
    setState(() => _search.text = p.dirname(last));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final root = ref.watch(materialRootProvider);
    final unitPath = _unitPath;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (unitPath != null)
                IconButton(
                  onPressed: () => setState(() => _unitPath = null),
                  icon: const Icon(Icons.arrow_back),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                ),
              Expanded(
                child: Text(
                  unitPath ?? 'unit_import'.tr(),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          Expanded(
            child: switch (root) {
              AsyncData(value: null) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'material_folder_hint'.tr(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.large),
                    FilledButton(
                      onPressed: () => chooseMaterialRoot(ref),
                      child: Text('material_folder_choose'.tr()),
                    ),
                  ],
                ),
              ),
              AsyncData() =>
                unitPath == null
                    ? _folderList(context)
                    : _UnitContents(
                        key: ValueKey(unitPath),
                        unitPath: unitPath,
                        groupId: widget.groupId,
                        date: widget.date,
                      ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }

  Widget _folderList(BuildContext context) {
    final folders = ref.watch(unitFoldersProvider);
    final words = _search.text.toLowerCase().split(RegExp(r'\s+'));
    final visible = [
      for (final folder in folders.value ?? const <String>[])
        if (words.every(folder.toLowerCase().contains)) folder,
    ];
    return Column(
      children: [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'unit_search'.tr(),
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () => setState(_search.clear),
                    icon: const Icon(Icons.clear),
                    tooltip: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Expanded(
          child: folders.isLoading
              ? const Center(child: CircularProgressIndicator())
              : visible.isEmpty
              ? Center(child: Text('unit_none_found'.tr()))
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) => ListTile(
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(p.basename(visible[index])),
                    subtitle: Text(p.dirname(visible[index])),
                    onTap: () => setState(() => _unitPath = visible[index]),
                  ),
                ),
        ),
      ],
    );
  }
}

class _UnitContents extends ConsumerStatefulWidget {
  const _UnitContents({
    required this.unitPath,
    required this.groupId,
    required this.date,
    super.key,
  });

  final String unitPath;
  final int groupId;
  final DateTime date;

  @override
  ConsumerState<_UnitContents> createState() => _UnitContentsState();
}

class _UnitContentsState extends ConsumerState<_UnitContents> {
  /// What the teacher does not want: documents by path, resources by index.
  final _skipped = <Object>{};
  bool _importing = false;
  Object? _error;

  @override
  Widget build(BuildContext context) {
    final unit = ref.watch(teachingUnitProvider(widget.unitPath));
    return unit.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => SingleChildScrollView(child: Text('$error')),
      data: (unit) {
        final theme = Theme.of(context);
        final count = unit.documents.length + unit.resources.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                children: [
                  for (final document in unit.documents)
                    _choice(document, p.basename(document), null),
                  for (final (index, resource) in unit.resources.indexed)
                    _choice(index, resource.title, resource.url),
                  if (_error != null)
                    Text(
                      '$_error',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            FilledButton(
              onPressed: _importing || _skipped.length == count
                  ? null
                  : () => _import(unit),
              child: Text(
                _importing ? 'unit_importing'.tr() : 'unit_import_confirm'.tr(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _choice(Object key, String title, String? subtitle) =>
      CheckboxListTile(
        value: !_skipped.contains(key),
        onChanged: _importing
            ? null
            : (selected) => setState(
                () => selected! ? _skipped.remove(key) : _skipped.add(key),
              ),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle),
      );

  Future<void> _import(TeachingUnit unit) async {
    setState(() {
      _importing = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final library = ref.read(selectedDatabasePathProvider);
    final repository = ref.read(lessonMaterialRepositoryProvider);
    final settings = ref.read(materialSettingsStoreProvider);
    final collectGarbage = ref.read(documentGarbageCollectorProvider);
    final temp = await Directory.systemTemp.createTemp('classi-unit-');
    try {
      final reader = (await ref.read(teachingUnitReaderProvider.future))!;
      final store = ref.read(attachmentStoreProvider)!;
      final folder = p.basename(unit.path);
      Future<RenderedDocument> render(String document) async {
        final name = p.basenameWithoutExtension(document);
        final output = File(p.join(temp.path, '$name.pdf'));
        await reader.render(document, output);
        final bytes = await output.readAsBytes();
        final stored = await store.put(bytes);
        return (
          title: '$folder · $name',
          fileName: '$folder-$name.pdf',
          sizeBytes: bytes.length,
          fileSha256: stored.sha256,
          fileKey: stored.key,
          sourcePath: p.relative(document, from: reader.root),
        );
      }

      final documents = await Future.wait([
        for (final document in unit.documents)
          if (!_skipped.contains(document)) render(document),
      ]);
      await repository.importUnit(
        groupId: widget.groupId,
        date: widget.date,
        unitPath: unit.path,
        commit: unit.commit,
        documents: documents,
        resources: [
          for (final (index, resource) in unit.resources.indexed)
            if (!_skipped.contains(index)) resource,
        ],
      );
      if (library != null) {
        await settings.setLastUnit(library, widget.groupId, unit.path);
      }
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text('unit_imported'.tr())));
      await collectGarbage();
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _importing = false);
      await temp.delete(recursive: true);
    }
  }
}
