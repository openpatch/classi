import 'dart:convert';

import 'package:classi/core/database/app_database.dart';
import 'package:classi/core/session/app_session_controller.dart';
import 'package:classi/core/providers/app_providers.dart';
import 'package:classi/features/exams/data/exam_repository.dart';
import 'package:classi/features/exams/domain/exam_structure.dart';
import 'package:classi/features/exams/domain/grade_scheme.dart';
import 'package:classi/features/exams/exam_providers.dart';
import 'package:classi/features/exams/ui/exam_screen.dart';
import 'package:classi/features/groups/group_detail_screen.dart';
import 'package:classi/shared/utils/formatting.dart';
import 'package:classi/shared/widgets/material_compat.dart';
import 'package:drift/drift.dart' show Value;
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_translation_loader.dart';

class _ExportSession extends ChangeNotifier implements AppSessionController {
  bool suspended = false;
  @override
  void suspendBackgroundLock() => suspended = true;
  @override
  void resumeBackgroundLock() => suspended = false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Renders every tab of the exam screen at [width] and fails on any
/// exception (layout overflows included). One width per test file: only the
/// first EasyLocalization of a file renders its translations.
void runExamScreenTabsTest(String name, double width, {bool variants = false}) {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  final date = DateTime(2026, 11, 3);
  Student student(int id, String first, String last) => Student(
    id: id,
    firstName: first,
    lastName: last,
    groupId: 1,
    createdAt: date,
    updatedAt: date,
  );
  final students = [
    student(1, 'Ada', 'Lovelace'),
    student(2, 'Grace', 'Hopper'),
    student(3, 'Alan', 'Turing'),
    student(4, 'Katherine', 'Johnson-With-A-Rather-Long-Name'),
  ];
  final group = Group(
    id: 1,
    name: '8a',
    colorHex: '#FF1E88E5',
    gradeScaleJson: encodeGradeScaleEntries(defaultGradeScaleEntries),
    gradeCategoriesJson: '[]',
    createdAt: date,
    updatedAt: date,
  );
  final exam = Exam(
    id: 5,
    groupId: 1,
    title: 'Klassenarbeit 1: Quadratische Gleichungen und Funktionen',
    date: date,
    categoryId: 'klassenarbeit',
    categoryName: 'Klassenarbeit',
    source: 'typst',
    gradeSchemeJson: GradeScheme(
      thresholds: [
        for (final t in defaultThresholdsFor(defaultGradeScaleEntries))
          GradeThreshold(
            label: t.label,
            minPercent: t.minPercent,
            sourceLabel: 'sehr gut ${t.label}',
          ),
      ],
    ).encode(),
    structureJson: const ExamStructureMeta(
      electiveGroups: [
        ElectiveGroupInfo(id: 'W', label: 'Wahlteil', countedTasks: 1),
      ],
      taskTitles: {'1': 'Gleichungen'},
    ).encode(),
    rubricSha256: 'abc',
    createdAt: date,
    updatedAt: date,
  );
  ExamItem item(
    int id,
    ExpectationKind kind,
    String task,
    double max, {
    String? part,
    String? label,
    String? group,
  }) => ExamItem(
    id: id,
    matchKey: 'k$id',
    kind: kind,
    task: task,
    part: part,
    groupKey: group,
    label: label,
    description:
        'Expectation $id with a description long enough to wrap on a phone screen',
    maxPoints: max,
    sortOrder: id,
  );
  final items = [
    item(1, ExpectationKind.regular, '1', 2, label: 'AFB I'),
    item(2, ExpectationKind.regular, '1', 3, label: 'AFB II'),
    item(3, ExpectationKind.alternative, '1', 0),
    item(4, ExpectationKind.regular, '2', 4, part: 'a', label: 'AFB III'),
    item(5, ExpectationKind.elective, '3', 3, group: 'W'),
    item(6, ExpectationKind.elective, '4', 3, group: 'W'),
    item(7, ExpectationKind.additional, '', 1),
  ];
  final snapshot = ExamSnapshot(
    exam: exam,
    items: items,
    meta: ExamStructureMeta.decode(exam.structureJson),
    scheme: GradeScheme.decode(exam.gradeSchemeJson),
    scores: {
      1: {1: 2, 2: 3, 4: 4, 5: 3, 7: 1},
      2: variants ? {1: 0} : {1: 1, 2: 1.5},
      4: {1: 0, 2: 0, 4: 1, 6: 2, 7: 0},
    },
    participants: {
      3: ExamParticipant(
        id: 1,
        examId: 5,
        studentId: 3,
        status: 'absent',
        assignedVariantId: variants ? 6 : null,
        makeupPending: !variants,
        createdAt: date,
        updatedAt: date,
      ),
    },
  );

  final later = ExamSnapshot(
    exam: exam.copyWith(
      id: 6,
      parentExamId: const Value(5),
      variantName: const Value('Later'),
      source: 'manual',
    ),
    items: [item(8, ExpectationKind.regular, '1', 38)],
    meta: const ExamStructureMeta(),
    scheme: snapshot.scheme,
    scores: const {
      3: {8: 19},
    },
    participants: const {},
  );
  {
    testWidgets(
      variants
          ? 'combined results link to a filtered variant on a $name'
          : 'every tab renders on a $name',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final session = _ExportSession();
        final picker = _RecordingFilePicker();
        final previousPicker = FilePickerPlatform.instance;
        FilePickerPlatform.instance = picker;
        addTearDown(() => FilePickerPlatform.instance = previousPicker);
        final saves = picker.saves;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appSessionProvider.overrideWith((ref) => session),
              examVariantsProvider(5).overrideWith(
                (ref) => Stream.value(variants ? [later.exam] : []),
              ),
              examSnapshotProvider(6).overrideWithValue(AsyncData(later)),
              examTypstChangedProvider(6).overrideWith((ref) async => false),
              examSnapshotProvider(5).overrideWithValue(AsyncData(snapshot)),
              examTypstChangedProvider(5).overrideWith((ref) async => true),
              groupProvider(1).overrideWith((ref) => Stream.value(group)),
              groupStudentsProvider(1)
                  .overrideWith((ref) => Stream.value(students)),
              typstSupportedProvider.overrideWithValue(true),
              selectedDatabasePathProvider.overrideWithValue(null),
            ],
            child: EasyLocalization(
              assetLoader: const TestTranslationLoader(),
              supportedLocales: const [Locale('en')],
              fallbackLocale: const Locale('en'),
              path: 'assets/translations',
              child: Builder(
                builder: (context) => MaterialApp(
                  locale: context.locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: appLocalizationDelegates(context),
                  home: const ExamScreen(groupId: 1, examId: 5),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        Future<void> checkCsvDialog({String? scope}) async {
          final button = find.text('exam_csv_export'.tr()).hitTestable();
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(find.text('exam_csv_summary'.tr()), findsOneWidget);
          expect(find.text('exam_csv_responses'.tr()), findsOneWidget);
          if (scope != null) expect(find.text(scope.tr()), findsOneWidget);
          await tester.tap(find.text('exam_csv_raw'.tr()).hitTestable());
          await tester.pumpAndSettle();
          expect(saves, hasLength(1));
          final call = saves.removeLast();
          expect(call.fileName, 'exam-raw.csv');
          final csv = utf8.decode(call.bytes);
          const root = 'paper,P1_I1,P1_I2,P1_I3,P1_I4,P1_I5,P1_I6';
          expect(csv.split('\r\n').first, switch (scope) {
            'exam_csv_selected' => 'paper,P2_I1',
            'exam_csv_all' => '$root,P2_I1',
            _ => root,
          });
          expect(session.suspended, isFalse);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        await checkCsvDialog(scope: variants ? 'exam_csv_all' : null);

        if (name == 'desktop' && !variants) {
          await tester.tap(find.byTooltip('exam_open_window'.tr()));
          await tester.pumpAndSettle();
          expect(find.text('exam_rubric'.tr()), findsOneWidget);
          expect(find.text('exam_solution'.tr()), findsNothing);
          expect(find.text('exam_task_sheet'.tr()), findsNothing);
          await tester.tapAt(const Offset(10, 100));
          await tester.pumpAndSettle();
        }

        if (variants) {
          expect(find.text('variant_all'.tr()), findsOneWidget);
          expect(find.textContaining('19 / 38'), findsOneWidget);
          expect(
            find.textContaining('exam_status_absent'.tr()),
            findsOneWidget,
          );
          await tester.tap(find.text('variant_all'.tr()));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Later').last);
          await tester.pumpAndSettle();
          await checkCsvDialog(scope: 'exam_csv_selected');
          expect(find.textContaining('Turing'), findsOneWidget);
          expect(find.textContaining('Lovelace'), findsNothing);
          expect(find.textContaining('19 / 38'), findsOneWidget);
          await tester.tap(find.byTooltip('variant_manage'.tr()));
          await tester.pumpAndSettle();
          expect(find.textContaining('Lovelace'), findsOneWidget);
          final marked = find.textContaining('variant_points_entered'.tr());
          expect(marked, findsNWidgets(3));
          await tester.tap(marked.first);
          await tester.pumpAndSettle();
          expect(
            find.text('variant_move'.tr(namedArgs: {'count': '1'})),
            findsOneWidget,
          );
          return;
        }
        expect(
          find.byType(MaterialBanner),
          findsOneWidget,
          reason: 'document changed',
        );
        await tester.tap(
          find.text('variant_schedule'.tr(namedArgs: {'count': '1'})),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('variant_move'.tr(namedArgs: {'count': '1'})),
          findsOneWidget,
        );
        final checked = tester
            .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
            .singleWhere((tile) => tile.value!);
        expect((checked.title! as Text).data, contains('Turing'));
        expect(
          (checked.subtitle! as Text).data,
          isNot(contains('variant_points_entered'.tr())),
        );
        expect(
          find.textContaining('variant_points_entered'.tr()),
          findsNWidgets(3),
        );
        await tester.tap(find.text('cancel'.tr()));
        await tester.pumpAndSettle();
        await tester.tap(find.text('variant_add'.tr()));
        await tester.pumpAndSettle();
        expect(find.text('variant_blank'.tr()), findsOneWidget);
        await tester.ensureVisible(find.text('variant_alternate'.tr()));
        await tester.tap(find.text('variant_alternate'.tr()));
        await tester.pumpAndSettle();
        expect(
          find.text('variant_move'.tr(namedArgs: {'count': '2'})),
          findsOneWidget,
        );
        await tester.tap(find.text('cancel'.tr()));
        await tester.pumpAndSettle();
        for (final tab in [
          'exam_tab_results',
          'exam_tab_points',
          'exam_tab_structure',
          'exam_tab_scheme',
          'exam_tab_analysis',
        ]) {
          await tester.ensureVisible(find.text(tab.tr()));
          await tester.pumpAndSettle();
          await tester.tap(find.text(tab.tr()));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: tab);
        }
        await checkCsvDialog();
        // Analysis lists the labels used as requirement levels.
        await tester.scrollUntilVisible(
          find.text('AFB III'),
          200,
          scrollable: find
              .byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
              )
              .hitTestable()
              .first,
        );
        expect(find.text('AFB III'), findsWidgets);
      },
    );
  }
}

/// Records save dialogs instead of opening them; every save is "cancelled".
class _RecordingFilePicker extends FilePickerPlatform {
  final saves = <({String fileName, Uint8List bytes})>[];

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    saves.add((fileName: fileName, bytes: bytes));
    return null;
  }
}
