import 'package:drift/drift.dart';

import 'groups_table.dart';
import 'students_table.dart';

/// A file the teacher keeps in the library: a worksheet for a group, a scan
/// for a student, material for one lesson, or something general.
///
/// The file itself lives encrypted in the library's documents folder (see
/// `AttachmentStore`), named by the SHA-256 of its encrypted bytes. The key
/// that decrypts it is stored here, so it is protected by the database's own
/// encryption and travels with the row: changing the passphrase re-keys the
/// database and never has to touch the files.
///
/// Where it belongs: [groupId] and/or [studentId], with [lessonDate] narrowing
/// a group file down to one day's lessons. All three `null` is a general file
/// of the library. The lesson is referenced by date rather than by session
/// row because lessons are recreated by WebUntis syncs and planning, and a
/// file should not disappear with them.
@DataClassName('Attachment')
class AttachmentsTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Display name, editable; starts as the original file name.
  TextColumn get title => text().withLength(min: 1, max: 200)();

  /// The name the file had when it was added. Its extension decides how the
  /// file is opened again.
  TextColumn get fileName => text().withLength(min: 1, max: 255)();

  IntColumn get sizeBytes => integer()();

  /// SHA-256 of the encrypted file in the documents folder.
  TextColumn get fileSha256 => text()();

  /// Base64 AES-256-GCM key of the file.
  TextColumn get fileKey => text()();

  /// An editable copy shares its immutable source file with the original.
  /// Only the copy has page strokes and appended board templates.
  TextColumn get annotationsJson => text().nullable()();

  TextColumn get note => text().nullable()();

  /// Tags (free text, also used as folders), as a JSON list of strings.
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();

  IntColumn get groupId => integer().nullable().references(
    GroupsTable,
    #id,
    onDelete: KeyAction.cascade,
  )();

  IntColumn get studentId => integer().nullable().references(
    StudentsTable,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// The day of the group's lessons this file belongs to, at midnight local
  /// time. Only meaningful together with [groupId].
  DateTimeColumn get lessonDate => dateTime().nullable()();

  /// The document this file was rendered from, relative to the material
  /// folder, and the Git commit it was rendered at (a trailing `+` means there
  /// were uncommitted changes). `null` for files added by hand.
  TextColumn get sourcePath => text().nullable()();

  TextColumn get sourceCommit => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// When this row was last modified. Used by the three-way sync merge to
  /// resolve concurrent edits to the same row (last-write-wins per row).
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
