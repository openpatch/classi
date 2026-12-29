import 'package:classi/core/database/app_database.dart';
import 'package:classi/core/providers/app_providers.dart';
import 'package:classi/features/exams/exam_providers.dart';
import 'package:classi/features/groups/group_repository.dart';
import 'package:classi/features/lessons/lesson_support.dart';
import 'package:classi/features/reviews/open_reviews_card.dart';
import 'package:classi/features/sessions/session_repository.dart';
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

  testWidgets('an open review is answered on a phone and disappears', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = AppDatabase.test(NativeDatabase.memory());
    final yesterday = normalizeLessonDate(
      DateTime.now().subtract(const Duration(days: 1)),
    );
    await tester.runAsync(() async {
      final groupId = await GroupRepository(db)
          .createGroup(name: '7f', gradeScale: defaultGradeScaleEntries);
      await SessionRepository(db).upsertSession(
        groupId: groupId,
        date: yesterday,
        categoryId: 'a',
        categoryName: 'a',
        label: 'Prozentwert berechnen mit Dreisatz und Formel',
        periodStart: 1,
        periodEnd: 2,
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
            activeSchoolYearIdProvider.overrideWithValue(null),
            bellTimesProvider.overrideWith((ref) async => const {}),
            typstSupportedProvider.overrideWithValue(false),
          ],
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: appLocalizationDelegates(context),
              home: Scaffold(
                body: ListView(children: const [OpenReviewsCard()]),
              ),
            ),
          ),
        ),
      ),
    );

    Future<void> settle() async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pumpAndSettle();
      }
    }

    await settle();
    expect(find.text('Offene Rückblicke: 1'), findsOneWidget);
    await tester.tap(find.textContaining('7f ·'));
    await settle();

    final save = find.widgetWithText(FilledButton, 'Speichern');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.tap(find.text('Gut'));
    await tester.tap(find.text('Nicht fertig'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Weiter bei …'),
      'Aufg. 4',
    );
    await settle();
    await tester.ensureVisible(save);
    await tester.tap(save);
    await settle();

    expect(find.textContaining('7f ·'), findsNothing);
    final review = (await tester.runAsync(
      () => db.select(db.lessonReviewsTable).getSingle(),
    ))!;
    expect(
      (review.rating, review.progress, review.continueAt),
      ('good', 'unfinished', 'Aufg. 4'),
    );
    expect(review.date, yesterday);

    // Closing waits for the query streams, whose timers run in fake time.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    final closed = db.close();
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => closed);
  });
}
