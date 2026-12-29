import 'dart:io';

import 'package:classi/features/exams/typst/typst_service.dart';
import 'package:classi/features/materials/teaching_unit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('imported files are helpers, included ones are documents', () {
    expect(
      documentsAmong({
        '/u/folien.typ': '#import "gemeinsam.typ": *',
        '/u/gemeinsam.typ': '#import "@local/x:0.1.0": *',
        '/u/tafelbild.typ': '',
        '/u/geruest.typ': '#include "tafelbild.typ"',
      }),
      ['/u/folien.typ', '/u/geruest.typ', '/u/tafelbild.typ'],
    );
  });

  test('textbook passages come from comments and arguments', () {
    expect(
      textbookPassages('''
// Buchbezug: EdM 7, 1.3, S. 24–26
// Buchbezug: kein eingeführtes Lehrwerk
#tafelbild(
  quelle: [EdM 7, S.~53–55],
)
'''),
      ['EdM 7, 1.3, S. 24–26', 'EdM 7, S. 53–55'],
    );
  });

  test('units are found below the root, hidden folders are not', () async {
    final root = await Directory.systemTemp.createTemp('units');
    addTearDown(() => root.delete(recursive: true));
    for (final path in ['a/01/x.typ', '.git/y.typ', 'b/readme.md']) {
      await File('${root.path}/$path').create(recursive: true);
    }
    expect(await findUnitFolders(root.path), ['a/01']);
  });

  test('reads links, passages and commit of a unit', () async {
    final root = await Directory.systemTemp.createTemp('unit');
    addTearDown(() => root.delete(recursive: true));
    final file = File('${root.path}/01/folien.typ');
    await file.create(recursive: true);
    await file.writeAsString('// Buchbezug: EdM 7, S. 1');

    final reader = TeachingUnitReader(
      root: root.path,
      typst: TypstService(
        configuredBinary: file.path,
        runner: (_, arguments, {workingDirectory}) async => ProcessResult(
          0,
          0,
          '[{"url":"https://example.org/a","body":{"func":"sequence",'
              '"children":[{"func":"text","text":"Zunahme"},{"func":"space"},'
              '{"func":"strong","body":{"func":"text","text":"üben"}}]}},'
              '{"url":"https://example.org/a","body":null},'
              '{"url":"mailto:x@example.org","body":null}]',
          '',
        ),
      ),
      runGit: (arguments) async => ProcessResult(
        0,
        0,
        arguments.contains('status') ? ' M folien.typ\n' : 'abc1234\n',
        '',
      ),
    );
    final unit = await reader.read('01');
    expect(unit.commit, 'abc1234+');
    expect(unit.resources, [
      (title: 'EdM 7, S. 1', url: null),
      (title: 'Zunahme üben', url: 'https://example.org/a'),
    ]);
  });
}
