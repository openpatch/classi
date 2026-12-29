import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../exams/typst/exam_typst_workflow.dart';
import '../exams/typst/typst_service.dart';
import 'material_repository.dart';

/// Folders below [root] that hold Typst documents, relative to it and sorted.
/// Hidden folders are skipped.
Future<List<String>> findUnitFolders(String root) async {
  final found = <String>[];
  Future<void> visit(Directory directory) async {
    var hasDocument = false;
    final children = <Directory>[];
    try {
      await for (final entry in directory.list(followLinks: false)) {
        final name = p.basename(entry.path);
        if (name.startsWith('.') || name == 'node_modules') continue;
        if (entry is Directory) children.add(entry);
        if (entry is File && name.endsWith('.typ')) hasDocument = true;
      }
    } on FileSystemException {
      return;
    }
    if (hasDocument) found.add(p.relative(directory.path, from: root));
    for (final child in children) {
      await visit(child);
    }
  }

  await visit(Directory(root));
  return found..sort();
}

/// What a unit folder offers for a lesson.
class TeachingUnit {
  const TeachingUnit({
    required this.path,
    required this.documents,
    required this.resources,
    required this.commit,
  });

  /// Relative to the material folder.
  final String path;

  /// Absolute paths of the documents that can be rendered.
  final List<String> documents;
  final List<ResourceDraft> resources;

  /// The commit the folder is at, with a trailing `+` when it has
  /// uncommitted changes, or `null` outside a Git repository.
  final String? commit;
}

/// Reads and renders units of the material folder [root] through Typst.
class TeachingUnitReader {
  TeachingUnitReader({
    required this.root,
    required this.typst,
    this.runGit = _runGit,
  });

  final String root;
  final TypstService typst;
  final Future<ProcessResult> Function(List<String> arguments) runGit;

  static Future<ProcessResult> _runGit(List<String> arguments) =>
      Process.run('git', arguments, stdoutEncoding: utf8, stderrEncoding: utf8);

  Future<TeachingUnit> read(String unitPath) async {
    final folder = Directory(p.join(root, unitPath));
    final sources = <String, String>{};
    await for (final entry in folder.list(followLinks: false)) {
      final name = p.basename(entry.path);
      if (entry is File && name.endsWith('.typ') && !name.startsWith('.')) {
        sources[entry.path] = await entry.readAsString();
      }
    }
    final documents = documentsAmong(sources);

    final resources = <ResourceDraft>[
      for (final document in documents)
        for (final passage in textbookPassages(sources[document]!))
          (title: passage, url: null),
    ];
    // Independent Typst processes, so they may as well run side by side.
    final links = await Future.wait([
      for (final document in documents)
        typst.links(
          main: File(document),
          root: Directory(TypstLink.guessRoot(document)),
        ),
    ]);
    for (final link in links.expand((list) => list)) {
      resources.add((
        title: link.title.isEmpty ? link.url : link.title,
        url: link.url,
      ));
    }

    final seen = <String>{};
    return TeachingUnit(
      path: unitPath,
      documents: documents,
      resources: [
        for (final resource in resources)
          if (seen.add(resource.url ?? resource.title)) resource,
      ],
      commit: await _commitOf(folder.path),
    );
  }

  /// Renders [document] into [output].
  Future<void> render(String document, File output) => typst.compile(
    input: File(document),
    root: Directory(TypstLink.guessRoot(document)),
    output: output,
  );

  Future<String?> _commitOf(String folder) async {
    try {
      final head = await runGit(['-C', folder, 'rev-parse', '--short', 'HEAD']);
      if (head.exitCode != 0) return null;
      final status = await runGit([
        '-C',
        folder,
        'status',
        '--porcelain',
        '--',
        '.',
      ]);
      final changed =
          status.exitCode == 0 && '${status.stdout}'.trim().isNotEmpty;
      return '${'${head.stdout}'.trim()}${changed ? '+' : ''}';
    } on ProcessException {
      return null;
    }
  }
}

/// The documents among [sources] (path to content): everything that no
/// sibling imports. An imported file is a helper; an included one is a
/// document that another one builds on.
List<String> documentsAmong(Map<String, String> sources) {
  final imports = RegExp(r'^\s*#import\s+"([^"@]+)"', multiLine: true);
  final helpers = {
    for (final MapEntry(key: path, value: source) in sources.entries)
      for (final match in imports.allMatches(source))
        p.normalize(p.join(p.dirname(path), match.group(1)!)),
  };
  return [
    for (final path in sources.keys)
      if (!helpers.contains(p.normalize(path))) path,
  ]..sort();
}

/// Textbook passages a document names, by convention in a comment
/// (`// Buchbezug: EdM 7, S. 24–26`, `// Source: …`) or a `quelle:`/`source:`
/// argument.
List<String> textbookPassages(String source) {
  final patterns = [
    RegExp(r'^\s*//\s*(?:Buchbezug|Source):\s*(.+)$', multiLine: true),
    RegExp(
      r'^\s*(?:quelle|source):\s*(?:"([^"]+)"|\[([^\]]+)\])',
      multiLine: true,
    ),
  ];
  return {
    for (final pattern in patterns)
      for (final match in pattern.allMatches(source))
        (match.group(1) ?? match.group(2)!).replaceAll('~', ' ').trim(),
  }.where((passage) => passage.contains(RegExp(r'\d'))).toList();
}
