import 'package:classi/core/database/app_database.dart';
import 'package:classi/core/providers/app_providers.dart';
import 'package:classi/core/security/key_service.dart';
import 'package:classi/core/storage/database_path_service.dart';
import 'package:classi/features/groups/group_repository.dart';
import 'package:classi/features/lessons/lesson_support.dart';
import 'package:classi/features/reviews/lesson_review.dart';
import 'package:classi/features/reviews/lesson_review_repository.dart';
import 'package:classi/features/schedule/lesson_cancellation.dart';
import 'package:classi/features/schedule/lesson_planning.dart';
import 'package:classi/features/schedule/lesson_schedule.dart';
import 'package:classi/features/schedule/lesson_slot_repository.dart';
import 'package:classi/features/sessions/session_repository.dart';
import 'package:classi/features/webuntis/webuntis_api.dart';
import 'package:classi/features/webuntis/webuntis_link.dart';
import 'package:classi/features/webuntis/webuntis_models.dart';
import 'package:classi/features/webuntis/webuntis_service.dart';
import 'package:classi/features/webuntis/webuntis_settings_service.dart';
import 'package:classi/features/webuntis/webuntis_timetable.dart';
import 'package:classi/shared/utils/formatting.dart';
import 'package:classi/shared/widgets/material_compat.dart';
import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_translation_loader.dart';

/// The next Monday that is not today; WebUntis cancelled its lesson.
final _monday = nextDateForWeekday(
  DateTime.monday,
  from: addDays(normalizeLessonDate(DateTime.now()), 1),
);

class _FakeService extends WebUntisService {
  _FakeService()
    : super(
        keyService: KeyService(),
        databasePathService: DatabasePathService(),
        settingsService: WebUntisSettingsService(),
      );

  bool fail = false;

  @override
  Future<WebUntisConnectionSettings?> connectionSettings() async =>
      const WebUntisConnectionSettings(
        server: 'example.webuntis.com',
        school: 'School',
        username: 'Teacher',
      );

  @override
  Future<WebUntisTimetable> loadTimetable({
    required DateTime start,
    required DateTime end,
    WebUntisGroupLink? link,
  }) async {
    if (fail) throw const WebUntisException(WebUntisErrorCode.network);
    return WebUntisTimetable(
      timeGrid: const WebUntisTimeGrid({
        DateTime.monday: [(start: 480, end: 525)],
      }),
      periods: [
        for (var week = 0; week < 4; week++)
          WebUntisPeriod(
            id: week + 1,
            lessonId: 50,
            startDateTime: DateTime(
              _monday.year,
              _monday.month,
              _monday.day + 7 * week,
              8,
            ),
            endDateTime: DateTime(
              _monday.year,
              _monday.month,
              _monday.day + 7 * week,
              8,
              45,
            ),
            elements: const [],
            cancelled: week == 0,
          ),
      ],
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late _FakeService service;
  late int groupId;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  setUp(() async {
    db = AppDatabase.test(NativeDatabase.memory());
    service = _FakeService();
    groupId = await GroupRepository(db).createGroup(
      name: '7f',
      gradeScale: defaultGradeScaleEntries,
      webuntisLessonIds: '50',
    );
    await LessonSlotRepository(db).replaceSlots(
      groupId: groupId,
      drafts: const [
        LessonSlotDraft(
          weekday: DateTime.monday,
          periodStart: 1,
          periodEnd: 1,
          categoryId: 'sonstige-mitarbeit',
        ),
      ],
    );
  });
  // Not closed: that waits for query streams whose timers belong to the
  // test's fake clock. It is in memory and ends with the test.

  /// Lets database work, which runs in real time, and the interface settle.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
    }
  }

  Future<void> pump(
    WidgetTester tester,
    Future<void> Function(BuildContext, WidgetRef) action,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          webUntisServiceProvider.overrideWithValue(service),
        ],
        child: EasyLocalization(
          assetLoader: const TestTranslationLoader(),
          supportedLocales: const [Locale('de')],
          fallbackLocale: const Locale('de'),
          startLocale: const Locale('de'),
          path: 'assets/translations',
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: appLocalizationDelegates(context),
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) => TextButton(
                    onPressed: () => action(context, ref),
                    child: const Text('go'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('go'));
    await settle(tester);
  }

  Future<void> fill(BuildContext context, WidgetRef ref) => fillTermWithLessons(
    context: context,
    ref: ref,
    groupId: groupId,
    schoolYearId: null,
    categories: const [],
  );

  // Plain queries in real time: awaiting a query stream hangs in fake time.
  Future<List<LessonReview>> storedReviews(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.lessonReviewsTable).get()))!;

  Future<Set<DateTime>> plannedDays(WidgetTester tester) async => {
    for (final session in (await tester.runAsync(
      () => SessionRepository(db).sessionsForGroup(groupId),
    ))!)
      session.date,
  };

  testWidgets('filling a term leaves out what WebUntis cancelled', (
    tester,
  ) async {
    await pump(tester, fill);
    await tester.tap(find.byType(ListTile).first);
    await settle(tester);

    final days = await plannedDays(tester);
    expect(days, isNot(contains(_monday)));
    expect(days, contains(addDays(_monday, 7)));
    expect(find.textContaining('1 entfallene'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(cancelledLessons(await storedReviews(tester)), {
      (groupId, _monday, 1),
    });
  });

  testWidgets('a term is filled and says so when WebUntis is unreachable', (
    tester,
  ) async {
    service.fail = true;
    await pump(tester, fill);
    await tester.tap(find.byType(ListTile).first);
    await settle(tester);

    expect(await plannedDays(tester), contains(_monday));
    expect(find.textContaining('nicht erreichbar'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a cancelled lesson just planned can be marked right away', (
    tester,
  ) async {
    await pump(
      tester,
      (context, ref) => checkPlannedLessonInWebUntis(
        context: context,
        ref: ref,
        groupId: groupId,
        date: _monday,
        periodStart: 1,
        periodEnd: 1,
      ),
    );
    expect(find.text('Diese Stunde entfällt laut WebUntis.'), findsOneWidget);
    await tester.tap(find.byType(SnackBarAction));
    await settle(tester);
    expect(cancelledLessons(await storedReviews(tester)), {
      (groupId, _monday, 1),
    });
  });

  testWidgets('marking a reviewed lesson asks before dropping the review', (
    tester,
  ) async {
    final reviews = LessonReviewRepository(db);
    await reviews.save(
      groupId: groupId,
      date: _monday,
      periodStart: 1,
      rating: LessonRating.good,
      progress: LessonProgress.done,
    );
    await pump(
      tester,
      (context, ref) => setLessonCancelled(
        context: context,
        ref: ref,
        groupId: groupId,
        date: _monday,
        periodStart: 1,
        cancelled: true,
      ),
    );
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.byType(TextButton).at(1));
    await settle(tester);
    expect((await storedReviews(tester)).single.rating, 'good');
  });
}
