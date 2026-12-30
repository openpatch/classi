import 'dart:io';

import 'package:classi/core/database/app_database.dart';
import 'package:classi/core/providers/app_providers.dart';
import 'package:classi/core/security/biometric_service.dart';
import 'package:classi/core/security/key_service.dart';
import 'package:classi/core/security/security_preferences_service.dart';
import 'package:classi/core/session/app_session_controller.dart';
import 'package:classi/core/storage/database_path_service.dart';
import 'package:classi/core/storage/library_backup_preferences_service.dart';
import 'package:classi/core/storage/library_backup_service.dart';
import 'package:classi/core/system_theme/system_theme_loader.dart';
import 'package:classi/features/attendance/attendance_repository.dart';
import 'package:classi/features/grades/grade_repository.dart';
import 'package:classi/features/groups/group_repository.dart';
import 'package:classi/features/lists/list_repository.dart';
import 'package:classi/features/notes/note_repository.dart';
import 'package:classi/features/reviews/lesson_review_repository.dart';
import 'package:classi/features/schedule/lesson_schedule.dart';
import 'package:classi/features/schedule/lesson_slot_repository.dart';
import 'package:classi/features/school_years/school_year_repository.dart';
import 'package:classi/features/sessions/session_repository.dart';
import 'package:classi/features/students/student_repository.dart';
import 'package:classi/shared/router/app_router.dart';
import 'package:classi/shared/theme/app_theme.dart';
import 'package:classi/shared/utils/formatting.dart';
import 'package:classi/shared/widgets/material_compat.dart';
import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_translation_loader.dart';

/// A session that is simply open on [db].
class _Session extends AppSessionController {
  _Session(this.db)
    : super(
        keyService: KeyService(),
        databasePathService: DatabasePathService(),
        securityPreferencesService: SecurityPreferencesService(),
        libraryBackupPreferencesService: LibraryBackupPreferencesService(),
        libraryBackupService: LibraryBackupService(),
        biometricService: BiometricService(),
      );
  final AppDatabase db;
  @override
  AppSessionStatus get status => AppSessionStatus.ready;
  @override
  AppDatabase? get database => db;
  @override
  Future<List<String>> sidecarPaths() async => const [];
}

/// Loads the real font: the test font's square glyphs are far wider than any
/// text a user sees and would report overflows that do not exist.
Future<void> _loadRoboto() async {
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}'
      '/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final weight in const ['Regular', 'Medium', 'Bold']) {
    loader.addFont(
      File('$fonts/Roboto-$weight.ttf')
          .readAsBytes()
          .then(ByteData.sublistView),
    );
  }
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('main screens fit phone, tablet and desktop widths', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final docs = Directory.systemTemp.createTempSync('classi-layout');
    addTearDown(() => docs.deleteSync(recursive: true));
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => docs.path,
    );
    await EasyLocalization.ensureInitialized();
    late AppDatabase db;
    late int g;
    late List<int> ids;
    await tester.runAsync(() async {
      await _loadRoboto();
      db = AppDatabase.test(NativeDatabase.memory());
      // Not closed: that waits for the screens' query streams, whose timers
      // belong to the test's fake clock. It is in memory and ends with it.
      final now = DateTime.now();
      final years = SchoolYearRepository(db);
      final year =
          (await years.currentSchoolYear())?.id ??
          await years.createSchoolYear(
            label: '2026/27',
            startDate: DateTime(2026, 8),
            endDate: DateTime(2027, 7, 31),
          );
      final groups = GroupRepository(db);
      final names = [
        '8A Mathematik',
        '9C Informatik',
        '10B Physik',
        'EF Informatik GK',
        'Q1 Mathematik LK',
        '7D Mathematik',
        'Robotik-AG',
      ];
      final colors = [
        '#FF1E88E5',
        '#FF43A047',
        '#FFF4511E',
        '#FF8E24AA',
        '#FF00897B',
        '#FFC0CA33',
        '#FF546E7A',
      ];
      final gids = <int>[];
      for (var i = 0; i < names.length; i++) {
        gids.add(
          await groups.createGroup(
            name: names[i],
            colorHex: colors[i],
            gradeScale: defaultGradeScaleEntries,
            schoolYearId: year,
          ),
        );
      }
      g = gids.first;
      final students = StudentRepository(db);
      const people = [
        'Ada Lovelace',
        'Grace Hopper',
        'Alan Turing',
        'Katherine Johnson',
        'Edsger Dijkstra',
        'Barbara Liskov',
        'Donald Knuth',
        'Margaret Hamilton',
        'Konrad Zuse',
        'Radia Perlman',
        'Emmy Noether',
        'Carl Friedrich Gauß',
        'Sophie Germain',
        'Leonhard Euler',
      ];
      ids = [
        for (final p in people)
          await students.addStudent(
            groupId: g,
            firstName: p.substring(0, p.lastIndexOf(' ')),
            lastName: p.split(' ').last,
          ),
      ];
      final slots = LessonSlotRepository(db);
      for (var i = 0; i < gids.length; i++) {
        await slots.replaceSlots(
          groupId: gids[i],
          drafts: [
            LessonSlotDraft(
              weekday: i % 5 + 1,
              periodStart: 1 + (i ~/ 5) * 2,
              periodEnd: 2 + (i ~/ 5) * 2,
              categoryId: 'sonstige-mitarbeit',
            ),
            LessonSlotDraft(
              weekday: (i + 2) % 5 + 1,
              periodStart: 5,
              periodEnd: 6,
              categoryId: 'sonstige-mitarbeit',
            ),
          ],
        );
      }
      final grades = GradeRepository(db);
      final sessions = SessionRepository(db);
      const topics = [
        'Lineare Funktionen',
        'Steigungsdreieck',
        'Gleichungssysteme lösen',
        'Wiederholung und Übung',
        'Textaufgaben',
      ];
      for (var k = 0; k < 5; k++) {
        final d = DateTime(now.year, now.month, now.day - 3 * k);
        await sessions.upsertSessionForDate(
          groupId: g,
          date: d,
          categoryId: 'sonstige-mitarbeit',
          categoryName: 'Sonstige Mitarbeit',
          label: topics[k],
        );
        for (var i = 0; i < ids.length; i++) {
          if ((i + k) % 3 == 0) continue;
          await grades.saveEntry(
            studentId: ids[i],
            date: d,
            sessionLabel: topics[k],
            value:
                defaultGradeScaleEntries[(i * 2 + k) %
                        defaultGradeScaleEntries.length]
                    .label,
            categoryId: k == 3 ? 'klassenarbeit' : 'sonstige-mitarbeit',
          );
        }
      }
      // Cancelled: today's lesson, and a slot of every weekday.
      final reviews = LessonReviewRepository(db);
      await reviews.markCancelled(groupId: g, date: now, periodStart: 0);
      for (var i = 1; i < gids.length; i++) {
        final weekday = (i + 2) % 5 + 1;
        await reviews.markCancelled(
          groupId: gids[i],
          date: DateTime(now.year, now.month, now.day - now.weekday + weekday),
          periodStart: 5,
        );
      }
      await AttendanceRepository(db).markAbsent(
        studentId: ids[2],
        date: DateTime(now.year, now.month, now.day),
        periodStart: 0,
      );
      final notes = NoteRepository(db);
      for (final (i, n) in [
        'Elterngespräch vereinbaren',
        'Arbeitsblätter für die nächste Stunde kopieren und die Lösungen auf den Server laden, damit alle darauf zugreifen können.',
        'Taschenrechner einsammeln',
        'Exkursion: Einverständniserklärungen fehlen noch von drei Lernenden.',
        'Sehr gute Präsentation',
      ].indexed) {
        await notes.saveNote(
          body: n,
          groupId: i.isEven ? g : gids[2],
          studentIds: i.isEven ? [ids[i]] : const [],
          isTodo: i != 4,
        );
      }
      final lists = ListRepository(db);
      for (final n in [
        'Einverständniserklärung',
        'Schulbücher',
        'Klassenkasse',
        'Laptop-Ausleihe',
      ]) {
        await lists.createListWithOptions(
          groupId: g,
          name: n,
          populateFromGroupStudents: true,
        );
      }
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final session = _Session(db);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        appSessionProvider.overrideWith((ref) => session),
        webUntisConnectionProvider.overrideWith((ref) async => null),
        bellTimesProvider.overrideWith((ref) async => {}),
      ],
    );
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      EasyLocalization(
        assetLoader: const TestTranslationLoader(),
        supportedLocales: const [Locale('de')],
        fallbackLocale: const Locale('de'),
        startLocale: const Locale('de'),
        path: 'assets/translations',
        child: UncontrolledProviderScope(
          container: container,
          child: Builder(
            builder: (context) => MaterialApp.router(
              debugShowCheckedModeBanner: false,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: appLocalizationDelegates(context),
              theme: buildAppTheme(Brightness.light, LoadedSystemTheme.none),
              builder: (c, child) => legacyMaterialBridge(child!),
              routerConfig: router,
            ),
          ),
        ),
      ),
    );
    final today = encodeDate(DateTime.now());
    final routes = {
      'timetable': '/timetable',
      'groups': '/groups',
      'group': '/groups/$g',
      'lesson': '/groups/$g/lesson?date=$today',
      'student': '/students/${ids[3]}',
      'summary': '/students/${ids[3]}/summary',
      'lists': '/lists',
      'list': '/lists/1',
      'notes': '/notes',
      'years': '/years',
      'settings': '/settings',
    };
    final errors = <String>[];
    final previousOnError = FlutterError.onError;
    var place = '';
    FlutterError.onError = (details) =>
        errors.add('$place: ${details.exceptionAsString().split('\n').first}');
    try {
      for (final width in const [390.0, 1000.0, 1600.0]) {
        tester.view.physicalSize = Size(width, 900);
        for (final MapEntry(key: name, value: route) in routes.entries) {
          place = '$name at $width';
          router.go(route);
          // Streams from the database need real time to arrive.
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 100));
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 15)),
            );
          }
          if (name == 'group') {
            expect(find.textContaining('Lovelace'), findsWidgets);
          }
          if (name == 'timetable') {
            expect(find.byIcon(Icons.event_busy_outlined), findsWidgets);
          }
          if (name == 'lesson') {
            expect(find.text('Findet doch statt'), findsOneWidget);
          }
          if (name == 'student') {
            await tester.tap(find.byType(Tab).at(1));
            for (var i = 0; i < 5; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
          }
        }
      }
    } finally {
      FlutterError.onError = previousOnError;
    }
    expect(errors, isEmpty);

    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
  });
}

String encodeDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
