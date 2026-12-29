import 'package:classi/core/providers/app_providers.dart';
import 'package:classi/core/security/biometric_service.dart';
import 'package:classi/core/security/key_service.dart';
import 'package:classi/core/security/security_preferences_service.dart';
import 'package:classi/core/session/app_session_controller.dart';
import 'package:classi/core/storage/database_path_service.dart';
import 'package:classi/core/storage/library_backup_preferences_service.dart';
import 'package:classi/core/storage/library_backup_service.dart';
import 'package:classi/core/sync/merge_service.dart';
import 'package:classi/features/settings/merge_conflicts_screen.dart';
import 'package:classi/shared/widgets/material_compat.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_translation_loader.dart';

final _day = DateTime(2027, 1, 12);

final _conflicts = [
  MergeConflict(
    key: 'grade_entries_table#7',
    tableName: 'grade_entries_table',
    kind: MergeConflictKind.edited,
    label: 'Anna Muster',
    date: _day,
    fields: const [
      MergeFieldDifference(column: 'value', thisDevice: '2', server: '4'),
    ],
  ),
  MergeConflict(
    key: 'lesson_reviews_table#3',
    tableName: 'lesson_reviews_table',
    kind: MergeConflictKind.edited,
    label: '7f',
    date: _day,
    fields: const [
      MergeFieldDifference(
        column: 'rating',
        thisDevice: 'good',
        server: 'mixed',
      ),
      MergeFieldDifference(
        column: 'continue_at',
        thisDevice: 'Aufg. 4',
        server: null,
      ),
    ],
  ),
  const MergeConflict(
    key: 'students_table#5',
    tableName: 'students_table',
    kind: MergeConflictKind.deletedOnServer,
    label: '7f · Ben Beispiel',
  ),
];

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('every entry needs a choice before merging', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final session = _Session();
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('de')],
        path: 'assets/translations',
        assetLoader: const TestTranslationLoader(),
        fallbackLocale: const Locale('de'),
        child: ProviderScope(
          overrides: [appSessionProvider.overrideWith((ref) => session)],
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: appLocalizationDelegates(context),
              home: const MergeConflictsScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Note: 2'), findsOneWidget);
    expect(find.text('Note: 4'), findsOneWidget);
    expect(find.text('Wie lief es? Gut\nWeiter bei … Aufg. 4'), findsOne);

    await tester.tap(find.text('Note: 4'));
    await tester.pump();
    final apply = find.widgetWithText(FilledButton, 'Zusammenführen');
    await tester.scrollUntilVisible(apply, 200);
    expect(tester.widget<FilledButton>(apply).onPressed, isNull);

    await tester.tap(find.text('gelöscht'));
    await tester.scrollUntilVisible(find.text('Alle von diesem Gerät'), -200);
    await tester.tap(find.text('Alle von diesem Gerät'));
    await tester.pump();
    await tester.tap(find.text('Note: 4'));
    await tester.pump();
    await tester.scrollUntilVisible(apply, 200);
    await tester.ensureVisible(apply);
    await tester.pumpAndSettle();
    await tester.tap(apply);
    await tester.pump();

    expect(session.choices, {
      'grade_entries_table#7': MergeSide.server,
      'lesson_reviews_table#3': MergeSide.thisDevice,
      'students_table#5': MergeSide.thisDevice,
    });
    expect(find.text('Konflikt gelöst.'), findsOneWidget);
  });
}

class _Session extends AppSessionController {
  _Session()
    : super(
        keyService: KeyService(),
        databasePathService: DatabasePathService(),
        securityPreferencesService: SecurityPreferencesService(),
        libraryBackupPreferencesService: LibraryBackupPreferencesService(),
        libraryBackupService: LibraryBackupService(),
        biometricService: BiometricService(),
      );

  Map<String, MergeSide>? choices;

  @override
  List<MergeConflict> get mergeConflicts => _conflicts;

  @override
  Future<String?> resolveMergeConflicts(Map<String, MergeSide> choices) async {
    this.choices = {...choices};
    return null;
  }
}
