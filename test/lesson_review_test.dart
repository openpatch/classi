import 'dart:convert';
import 'dart:io';

import 'package:classi/core/database/app_database.dart';
import 'package:classi/features/groups/group_repository.dart';
import 'package:classi/features/materials/material_repository.dart';
import 'package:classi/features/reviews/lesson_review.dart';
import 'package:classi/features/reviews/lesson_review_repository.dart';
import 'package:classi/features/reviews/review_export.dart';
import 'package:classi/features/sessions/session_repository.dart';
import 'package:classi/shared/utils/formatting.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

void main() {
  late AppDatabase db;
  late int groupId;

  setUp(() async {
    db = AppDatabase.test(NativeDatabase.memory());
    groupId = await GroupRepository(db)
        .createGroup(name: '7f', gradeScale: defaultGradeScaleEntries);
  });
  tearDown(() => db.close());

  Future<void> hold(DateTime date, int period, {String category = 'a'}) =>
      SessionRepository(db).upsertSession(
        groupId: groupId,
        date: date,
        categoryId: category,
        categoryName: category,
        label: category == 'a' ? 'Prozentwert' : '',
        periodStart: period,
        periodEnd: period == 0 ? 0 : period + 1,
      );

  Future<List<OpenReview>> open(
    DateTime now, {
    Map<int, List<({int start, int end})>> bells = const {},
  }) async => openReviews(
    sessions: await db.select(db.sessionsTable).get(),
    reviews: await LessonReviewRepository(db).watchAll().first,
    groups: {for (final g in await db.select(db.groupsTable).get()) g.id: g},
    bellTimes: bells,
    now: now,
  );

  group('open reviews', () {
    final now = DateTime(2027, 1, 12, 10);

    test('each held lesson once, none from the future or long ago', () async {
      await hold(DateTime(2027, 1, 11), 1);
      await hold(DateTime(2027, 1, 11), 1, category: 'b');
      await hold(DateTime(2027, 1, 11), 0);
      await hold(DateTime(2027, 1, 12), 3);
      await hold(DateTime(2027, 1, 13), 1);
      await hold(DateTime(2026, 11, 3), 1);

      final result = await open(now);
      expect(
        [for (final r in result) (r.date.day, r.periodStart, r.topic)],
        [(12, 3, 'Prozentwert'), (11, 1, 'Prozentwert')],
      );
    });

    test('a lesson still running is not asked for yet', () async {
      await hold(DateTime(2027, 1, 12), 1);
      final bells = {
        DateTime.tuesday: [(start: 480, end: 525), (start: 530, end: 575)],
      };
      expect(await open(DateTime(2027, 1, 12, 9), bells: bells), isEmpty);
      expect(await open(DateTime(2027, 1, 12, 10), bells: bells), hasLength(1));
    });

    test('stays open over weeks until reviewed or cancelled', () async {
      final reviews = LessonReviewRepository(db);
      await hold(DateTime(2027, 1, 11), 1);
      await hold(DateTime(2027, 1, 12), 3);
      await reviews.save(
        groupId: groupId,
        date: DateTime(2027, 1, 12),
        periodStart: 3,
        rating: LessonRating.good,
        progress: LessonProgress.done,
      );
      await db
          .update(db.lessonReviewsTable)
          .write(
            LessonReviewsTableCompanion(
              createdAt: Value(DateTime(2027, 1, 12)),
            ),
          );

      final later = DateTime(2027, 3, 1);
      expect((await open(later)).single.date, DateTime(2027, 1, 11));

      await reviews.markCancelled(
        groupId: groupId,
        date: DateTime(2027, 1, 11),
        periodStart: 1,
      );
      expect(await open(later), isEmpty);
    });
  });

  test('a cancelled mark does not start the reviews and can go', () async {
    final reviews = LessonReviewRepository(db);
    final date = DateTime(2027, 1, 11);
    await reviews.markCancelled(groupId: groupId, date: date, periodStart: 1);
    final now = DateTime(2099, 1, 20);
    final all = await reviews.watchAll().first;
    expect(reviewsStart(all, now), DateTime(2099, 1, 13));
    expect(cancelledLessons(all), {(groupId, date, 1)});

    await reviews.save(
      groupId: groupId,
      date: date,
      periodStart: 3,
      rating: LessonRating.good,
      progress: LessonProgress.done,
    );
    for (final period in [1, 3]) {
      await reviews.clearCancelled(
        groupId: groupId,
        date: date,
        periodStart: period,
      );
    }
    expect((await reviews.watchAll().first).single.periodStart, 3);
  });

  test('a cancelled day covers its lessons until one takes place', () async {
    final reviews = LessonReviewRepository(db);
    final date = DateTime(2027, 1, 11);
    await hold(date, 1);
    await reviews.markCancelled(groupId: groupId, date: date, periodStart: 0);
    expect(await open(DateTime(2027, 1, 12)), isEmpty);
    await reviews.clearCancelled(groupId: groupId, date: date, periodStart: 1);
    expect(await reviews.watchAll().first, isEmpty);
    expect(await open(DateTime(2027, 1, 12)), hasLength(1));
  });

  test('saving again replaces the review, cancelling drops answers', () async {
    final reviews = LessonReviewRepository(db);
    final date = DateTime(2027, 1, 12);
    Future<void> save(LessonRating rating, {String? issue}) => reviews.save(
      groupId: groupId,
      date: date,
      periodStart: 1,
      rating: rating,
      progress: LessonProgress.unfinished,
      continueAt: ' Aufg. 4 ',
      issue: issue,
      issueSource: 'folien.typ',
    );
    await save(LessonRating.good);
    await save(LessonRating.poor, issue: '  ');

    var review = (await reviews.watchAll().first).single;
    expect(review.rating, 'poor');
    expect(review.continueAt, 'Aufg. 4');
    expect(review.issue, isNull);
    expect(review.issueSource, isNull);

    await reviews.markCancelled(groupId: groupId, date: date, periodStart: 1);
    review = (await reviews.watchAll().first).single;
    expect(review.cancelled, isTrue);
    expect(review.rating, isNull);
    expect(review.continueAt, isNull);
  });

  test(
    'taking a unit over twice refreshes it and keeps written copies',
    () async {
      final material = LessonMaterialRepository(db);
      final date = DateTime(2027, 1, 12);
      Future<void> import(String hash, String commit) => material.importUnit(
        groupId: groupId,
        date: date,
        unitPath: 'k07/03',
        commit: commit,
        documents: [
          (
            title: 'Tafelbild',
            fileName: 'tafelbild.pdf',
            sizeBytes: 3,
            fileSha256: hash,
            fileKey: 'key-$hash',
            sourcePath: 'k07/03/tafelbild.typ',
          ),
        ],
        resources: [
          (title: 'EdM 7, S. 54', url: null),
          (title: 'Üben', url: 'https://example.org/a'),
        ],
      );
      await import('one', 'aaa');
      final original = await db.select(db.attachmentsTable).getSingle();
      await db
          .into(db.attachmentsTable)
          .insert(
            original
                .copyWith(annotationsJson: const Value('{}'))
                .toCompanion(false)
                .copyWith(id: const Value.absent()),
          );
      await import('two', 'bbb');

      final rows = await db.select(db.attachmentsTable).get();
      expect(
        [for (final r in rows) (r.fileSha256, r.sourceCommit)],
        [('two', 'bbb'), ('one', 'aaa')],
      );
      expect(await material.watchResources(groupId, date).first, hasLength(2));
    },
  );

  test('the export carries the review, not descriptions or students', () async {
    final date = DateTime(2027, 1, 12);
    await db
        .into(db.studentsTable)
        .insert(
          StudentsTableCompanion.insert(
            firstName: 'Ada',
            lastName: 'Lovelace',
            groupId: groupId,
          ),
        );
    await hold(date, 1);
    await db
        .update(db.sessionsTable)
        .write(const SessionsTableCompanion(description: Value('geheim')));
    await LessonReviewRepository(db).save(
      groupId: groupId,
      date: date,
      periodStart: 1,
      rating: LessonRating.mixed,
      progress: LessonProgress.unfinished,
      continueAt: 'Aufg. 4',
    );

    final temp = await Directory.systemTemp.createTemp('review-export');
    addTearDown(() => temp.delete(recursive: true));
    expect(await writeReviewExports(db, temp.path), 1);
    expect(await writeReviewExports(db, temp.path), 0);

    final file =
        Directory('${temp.path}/$reviewExportFolder').listSync().single as File;
    expect(file.path, endsWith('/7f.json'));
    final text = await file.readAsString();
    expect(text, isNot(contains('Lovelace')));
    expect(text, isNot(contains('geheim')));
    final lesson = (jsonDecode(text) as Map)['lessons'][0] as Map;
    expect(lesson['date'], '2027-01-12');
    expect(lesson['periods'], [1, 2]);
    expect(lesson['topic'], 'Prozentwert');
    expect(lesson['progress'], 'unfinished');
    expect(lesson['continueAt'], 'Aufg. 4');

    await expectLater(
      writeReviewExports(db, '${temp.path}/missing'),
      throwsA(isA<FileSystemException>()),
    );
  });

  test('a v40 library gains the review tables and keeps its files', () async {
    final temp = await Directory.systemTemp.createTemp('v40');
    addTearDown(() => temp.delete(recursive: true));
    final file = File('${temp.path}/v40.db');
    final old = AppDatabase.test(NativeDatabase(file));
    final id = await GroupRepository(old)
        .createGroup(name: '8a', gradeScale: defaultGradeScaleEntries);
    await old
        .into(old.attachmentsTable)
        .insert(
          AttachmentsTableCompanion.insert(
            title: 'Blatt',
            fileName: 'blatt.pdf',
            sizeBytes: 1,
            fileSha256: 'x',
            fileKey: 'y',
            groupId: Value(id),
          ),
        );
    await old.close();
    final raw = sqlite3.sqlite3.open(file.path);
    raw
      ..execute('DROP TABLE lesson_reviews_table')
      ..execute('DROP TABLE lesson_resources_table')
      ..execute('ALTER TABLE attachments_table DROP COLUMN source_path')
      ..execute('ALTER TABLE attachments_table DROP COLUMN source_commit')
      ..execute('PRAGMA user_version = 40')
      ..close();

    final migrated = AppDatabase.test(NativeDatabase(file));
    addTearDown(migrated.close);
    final attachment = await migrated
        .select(migrated.attachmentsTable)
        .getSingle();
    expect(attachment.title, 'Blatt');
    expect(attachment.sourcePath, isNull);
    await LessonReviewRepository(migrated).save(
      groupId: id,
      date: DateTime(2027),
      periodStart: 1,
      rating: LessonRating.good,
      progress: LessonProgress.done,
    );
    final triggers = await migrated
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'trigger' "
          "AND tbl_name LIKE 'lesson_re%'",
        )
        .get();
    expect(triggers, hasLength(2));
  });
}
