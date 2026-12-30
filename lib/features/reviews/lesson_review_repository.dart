import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import 'lesson_review.dart';

class LessonReviewRepository {
  LessonReviewRepository(this._db);

  final AppDatabase _db;

  Stream<List<LessonReview>> watchAll() => (_db.select(
    _db.lessonReviewsTable,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  Future<LessonReview?> find({
    required int groupId,
    required DateTime date,
    required int periodStart,
  }) =>
      (_db.select(_db.lessonReviewsTable)..where(
            (t) =>
                t.groupId.equals(groupId) &
                t.date.equals(DateTime(date.year, date.month, date.day)) &
                t.periodStart.equals(periodStart),
          ))
          .getSingleOrNull();

  Future<void> save({
    required int groupId,
    required DateTime date,
    required int periodStart,
    required LessonRating rating,
    required LessonProgress progress,
    String? continueAt,
    String? issue,
    String? issueSource,
    String? nextTime,
  }) {
    final issueText = _text(issue);
    return _upsert(
      LessonReviewsTableCompanion.insert(
        groupId: groupId,
        date: DateTime(date.year, date.month, date.day),
        periodStart: Value(periodStart),
        cancelled: const Value(false),
        rating: Value(rating.name),
        progress: Value(progress.name),
        continueAt: Value(_text(continueAt)),
        issue: Value(issueText),
        issueSource: Value(issueText == null ? null : _text(issueSource)),
        nextTime: Value(_text(nextTime)),
      ),
    );
  }

  /// Records that the lesson did not take place. Answers given earlier are
  /// dropped: there was nothing to look back at.
  Future<void> markCancelled({
    required int groupId,
    required DateTime date,
    required int periodStart,
  }) => _upsert(
    LessonReviewsTableCompanion.insert(
      groupId: groupId,
      date: DateTime(date.year, date.month, date.day),
      periodStart: Value(periodStart),
      cancelled: const Value(true),
      rating: const Value(null),
      progress: const Value(null),
      continueAt: const Value(null),
      issue: const Value(null),
      issueSource: const Value(null),
      nextTime: const Value(null),
    ),
  );

  /// Takes the cancelled mark off the lessons starting in [periodStart] to
  /// [periodEnd]: they take place after all. A mark for the whole day goes
  /// too, since it would still cover them. Written reviews stay.
  Future<void> clearCancelled({
    required int groupId,
    required DateTime date,
    required int periodStart,
    int? periodEnd,
  }) =>
      (_db.delete(_db.lessonReviewsTable)..where(
            (t) =>
                t.cancelled.equals(true) &
                t.groupId.equals(groupId) &
                t.date.equals(DateTime(date.year, date.month, date.day)) &
                (t.periodStart.equals(0) |
                    t.periodStart.isBetweenValues(
                      periodStart,
                      periodEnd ?? periodStart,
                    )),
          ))
          .go();

  Future<void> _upsert(LessonReviewsTableCompanion row) => _db
      .into(_db.lessonReviewsTable)
      .insert(
        row,
        onConflict: DoUpdate(
          (_) => row,
          target: [
            _db.lessonReviewsTable.groupId,
            _db.lessonReviewsTable.date,
            _db.lessonReviewsTable.periodStart,
          ],
        ),
      );

  static String? _text(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
