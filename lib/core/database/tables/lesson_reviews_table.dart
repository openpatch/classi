import 'package:drift/drift.dart';

import 'groups_table.dart';

/// The teacher's short look back at one lesson.
///
/// The lesson is referenced by group, day and first period rather than by
/// session row because lessons are recreated by WebUntis syncs and planning,
/// and a review should not disappear with them.
@DataClassName('LessonReview')
class LessonReviewsTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get groupId =>
      integer().references(GroupsTable, #id, onDelete: KeyAction.cascade)();

  /// The day of the lesson, at midnight local time.
  DateTimeColumn get date => dateTime()();

  /// First period of the lesson, 0 for a whole-day entry.
  IntColumn get periodStart => integer().withDefault(const Constant(0))();

  /// The lesson did not take place, so there is nothing to look back at.
  BoolColumn get cancelled => boolean().withDefault(const Constant(false))();

  /// `good`, `mixed` or `poor`; `null` for a cancelled lesson.
  TextColumn get rating => text().nullable()();

  /// `done`, `unfinished` or `ahead`; `null` for a cancelled lesson.
  TextColumn get progress => text().nullable()();

  /// Where the next lesson picks up.
  TextColumn get continueAt => text().nullable()();

  /// A mistake in the material, and which file or page it is in.
  TextColumn get issue => text().nullable()();

  TextColumn get issueSource => text().nullable()();

  /// What to do differently next time.
  TextColumn get nextTime => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {groupId, date, periodStart},
  ];
}
