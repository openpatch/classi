import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../exams/exam_providers.dart';
import '../materials/material_providers.dart';
import 'lesson_review.dart';
import 'lesson_review_repository.dart';
import 'review_export.dart';

final lessonReviewRepositoryProvider = Provider<LessonReviewRepository>(
  (ref) => LessonReviewRepository(ref.watch(databaseProvider)),
);

final _reviewsProvider = StreamProvider.autoDispose<List<LessonReview>>(
  (ref) => ref.watch(lessonReviewRepositoryProvider).watchAll(),
);

/// Every lesson marked as cancelled, across all groups.
final cancelledLessonsProvider = Provider.autoDispose<Set<CancelledLesson>>(
  (ref) => cancelledLessons(ref.watch(_reviewsProvider).value ?? const []),
);

final _reviewGroupsProvider = StreamProvider.autoDispose<List<Group>>(
  (ref) => ref
      .watch(groupRepositoryProvider)
      .watchActiveGroups(schoolYearId: ref.watch(activeSchoolYearIdProvider)),
);

final _heldSessionsProvider = StreamProvider.autoDispose
    .family<List<Session>, (DateTime, DateTime)>(
      (ref, range) => ref
          .watch(sessionRepositoryProvider)
          .watchSessionsInRange(start: range.$1, end: range.$2),
    );

/// Held lessons of the shown school year that still need a review.
final openReviewsProvider = Provider.autoDispose<List<OpenReview>>((ref) {
  // Lessons end while the app stays open.
  final timer = Timer(const Duration(minutes: 5), ref.invalidateSelf);
  ref.onDispose(timer.cancel);

  final reviews = ref.watch(_reviewsProvider).value;
  final groups = ref.watch(_reviewGroupsProvider).value;
  if (reviews == null || groups == null) return const [];
  final now = DateTime.now();
  final range = (
    reviewsStart(reviews, now),
    DateTime(now.year, now.month, now.day),
  );
  return openReviews(
    sessions: ref.watch(_heldSessionsProvider(range)).value ?? const [],
    reviews: reviews,
    groups: {for (final group in groups) group.id: group},
    bellTimes: ref.watch(bellTimesProvider).value ?? const {},
    now: now,
  );
});

/// Keeps the exported reviews in the material folder up to date while the
/// app runs on desktop, including reviews written on the phone once they
/// have been synced. Does nothing without a material folder.
final reviewExportProvider = StreamProvider<int>((ref) async* {
  if (!ref.watch(typstSupportedProvider)) return;
  final root = await ref.watch(materialRootProvider.future);
  if (root == null) return;
  final db = ref.watch(databaseProvider);
  yield await writeReviewExports(db, root);
  final updates = db.tableUpdates(
    TableUpdateQuery.onAllTables([
      db.lessonReviewsTable,
      db.lessonResourcesTable,
      db.attachmentsTable,
      db.sessionsTable,
      db.groupsTable,
    ]),
  );
  await for (final _ in updates) {
    yield await writeReviewExports(db, root);
  }
});
