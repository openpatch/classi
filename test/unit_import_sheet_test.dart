import 'dart:io';

import 'package:classi/core/database/app_database.dart';
import 'package:classi/core/providers/app_providers.dart';
import 'package:classi/features/attachments/data/attachment_store.dart';
import 'package:classi/features/attachments/ui/attachment_list.dart';
import 'package:classi/features/exams/exam_providers.dart';
import 'package:classi/features/exams/typst/typst_service.dart';
import 'package:classi/features/groups/group_repository.dart';
import 'package:classi/features/materials/material_providers.dart';
import 'package:classi/features/materials/teaching_unit.dart';
import 'package:classi/shared/utils/formatting.dart';
import 'package:classi/shared/widgets/material_compat.dart';
import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_translation_loader.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('a unit is taken over into the lesson', (tester) async {
    tester.view
      ..physicalSize = const Size(900, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final date = DateTime(2027, 1, 12);
    final db = AppDatabase.test(NativeDatabase.memory());
    late Directory temp;
    late int groupId;
    await tester.runAsync(() async {
      temp = await Directory.systemTemp.createTemp('unit-import');
      for (final path in ['k07/03-prozentwert/tafelbild.typ', 'k08/x.typ']) {
        final file = File('${temp.path}/material/$path');
        await file.create(recursive: true);
        await file.writeAsString('// Buchbezug: EdM 7, S. 53–55');
      }
      groupId = await GroupRepository(db)
          .createGroup(name: '7f', gradeScale: defaultGradeScaleEntries);
    });
    addTearDown(() => temp.deleteSync(recursive: true));
    final root = '${temp.path}/material';
    final library = '${temp.path}/library.classi';
    final reader = TeachingUnitReader(
      root: root,
      typst: TypstService(
        configuredBinary: '$root/k08/x.typ',
        runner: (_, arguments, {workingDirectory}) async {
          if (arguments.first == 'compile') {
            await File(arguments.last).writeAsString('%PDF');
            return ProcessResult(0, 0, '', '');
          }
          return ProcessResult(
            0,
            0,
            '[{"url":"https://example.org/ueben","body":{"text":"Üben"}}]',
            '',
          );
        },
      ),
      runGit: (_) async => ProcessResult(0, 128, '', ''),
    );

    // Walking folders needs real time, which the providers do not get here.
    late List<String> folders;
    late TeachingUnit unit;
    await tester.runAsync(() async {
      folders = await findUnitFolders(root);
      unit = await reader.read(
        folders.singleWhere((f) => f.endsWith('03-prozentwert')),
      );
    });

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('de')],
        path: 'assets/translations',
        assetLoader: const TestTranslationLoader(),
        fallbackLocale: const Locale('de'),
        child: ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            selectedDatabasePathProvider.overrideWithValue(library),
            typstSupportedProvider.overrideWithValue(true),
            materialRootProvider.overrideWith((ref) async => root),
            teachingUnitReaderProvider.overrideWith((ref) async => reader),
            unitFoldersProvider.overrideWith((ref) async => folders),
            teachingUnitProvider(unit.path).overrideWith((ref) async => unit),
          ],
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: appLocalizationDelegates(context),
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showLessonAttachmentsSheet(
                      context,
                      groupId: groupId,
                      date: date,
                    ),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(milliseconds: 500));
      expect(finder, findsWidgets);
    }

    await waitFor(find.text('open'));
    await tester.tap(find.text('open'));
    await waitFor(find.text('Einheit übernehmen'));
    await tester.tap(find.text('Einheit übernehmen'));
    await waitFor(find.text('Einheit suchen'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Einheit suchen'),
      'k07 03-prozentwert',
    );
    await waitFor(find.text('03-prozentwert'));
    expect(find.text('k08'), findsNothing);
    await tester.tap(find.text('03-prozentwert'));
    await waitFor(find.text('tafelbild.typ'));
    await tester.tap(find.text('In die Stunde übernehmen'));
    await waitFor(find.text('Einheit übernommen'));
    await waitFor(find.text('03-prozentwert · tafelbild'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('EdM 7, S. 53–55'), findsOneWidget);
    await tester.runAsync(() async {
      final file = await db.select(db.attachmentsTable).get();
      final tafelbild = file.singleWhere(
        (a) => a.title == '03-prozentwert · tafelbild',
      );
      expect(tafelbild.sourcePath, endsWith('03-prozentwert/tafelbild.typ'));
      expect(tafelbild.lessonDate, date);
      final bytes = await AttachmentStore(library)
          .read(hash: tafelbild.fileSha256, key: tafelbild.fileKey);
      expect(String.fromCharCodes(bytes!.take(4)), '%PDF');
    });

    await tester.tap(find.byTooltip('QR-Code zeigen').first);
    await waitFor(find.byType(Dialog));
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('https://example.org/ueben'),
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    final closed = db.close();
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => closed);
  });
}
