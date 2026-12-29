import 'package:drift/drift.dart';

import 'groups_table.dart';

/// Something a lesson day of a group refers to that is not a file: a web page
/// or a textbook passage. Files are attachments.
@DataClassName('LessonResource')
class LessonResourcesTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get groupId =>
      integer().references(GroupsTable, #id, onDelete: KeyAction.cascade)();

  /// The day of the group's lessons, at midnight local time.
  DateTimeColumn get lessonDate => dateTime()();

  TextColumn get title => text().withLength(min: 1, max: 300)();

  /// The page to open, or `null` for a plain reference such as
  /// "EdM 7, S. 53–55".
  TextColumn get url => text().nullable()();

  /// The unit folder this came from, relative to the material folder.
  TextColumn get sourcePath => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
