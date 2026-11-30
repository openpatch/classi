import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:classi/core/database/app_database.dart';
import 'package:classi/core/storage/library_backup_service.dart';
import 'package:classi/features/attachments/data/attachment_repository.dart';
import 'package:classi/features/attachments/data/attachment_store.dart';
import 'package:classi/features/exams/data/exam_document_store.dart';
import 'package:classi/features/groups/group_repository.dart';
import 'package:classi/shared/utils/formatting.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;
  late String library;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('attachments');
    library = '${temp.path}/source.classi';
    await Directory(library).create();
    await File('$library/data.db').writeAsString('db');
    await File('$library/data.db.security.json').writeAsString('security');
  });

  tearDown(() => temp.delete(recursive: true));

  group('AttachmentStore', () {
    test('encrypts at rest and decrypts with the right key only', () async {
      final store = AttachmentStore(library);
      const secret = 'Zeugnisbemerkung für Ada Lovelace';
      final stored = await store.put(_bytes(secret));

      final file = store.fileFor(stored.sha256);
      expect(file.path, '$library/documents/${stored.sha256}.enc');
      expect(isDocumentFileName(file.uri.pathSegments.last), isTrue);
      final raw = await file.readAsBytes();
      expect(utf8.decode(raw, allowMalformed: true), isNot(contains('Ada')));

      final read = await store.read(hash: stored.sha256, key: stored.key);
      expect(utf8.decode(read!), secret);

      final other = await store.put(_bytes('other'));
      expect(await store.read(hash: stored.sha256, key: other.key), isNull);
      expect(await store.read(hash: stored.sha256, key: 'not base64!'), isNull);
    });

    test('the same content twice gets two files and two keys', () async {
      final store = AttachmentStore(library);
      final a = await store.put(_bytes('same'));
      final b = await store.put(_bytes('same'));
      expect(a.sha256, isNot(b.sha256));
      expect(a.key, isNot(b.key));
    });

    test('a damaged or missing file reads as null', () async {
      final store = AttachmentStore(library);
      final stored = await store.put(_bytes('worksheet'));
      final file = store.fileFor(stored.sha256);
      final bytes = await file.readAsBytes();
      bytes[bytes.length - 1] ^= 1;
      await file.writeAsBytes(bytes);
      expect(await store.read(hash: stored.sha256, key: stored.key), isNull);

      await file.delete();
      expect(await store.read(hash: stored.sha256, key: stored.key), isNull);
    });

    test('refuses files over the limit', () async {
      final store = AttachmentStore(library);
      expect(
        () => store.put(Uint8List(maxAttachmentBytes + 1)),
        throwsA(isA<AttachmentTooLargeException>()),
      );
    });

    test('a cleanup that knows both kinds keeps both', () async {
      final attachments = AttachmentStore(library);
      final exams = ExamDocumentStore(library);
      final kept = await attachments.put(_bytes('kept'));
      final dropped = await attachments.put(_bytes('dropped'));
      final pdf = File('${temp.path}/task.pdf');
      await pdf.writeAsString('task sheet');
      final examHash = await exams.put(pdf);

      expect(await exams.collectGarbage({kept.sha256, examHash}), 1);
      expect(await attachments.fileFor(kept.sha256).exists(), isTrue);
      expect(await attachments.fileFor(dropped.sha256).exists(), isFalse);
      expect(await exams.fileFor(examHash).exists(), isTrue);
    });

    test('attachments travel with a backup', () async {
      final store = AttachmentStore(library);
      final stored = await store.put(_bytes('scan'));
      final service = LibraryBackupService();
      final bytes = await service.buildBackupArchive(library);
      final names = ZipDecoder().decodeBytes(bytes).files.map((f) => f.name);
      expect(names, contains('documents/${stored.sha256}.enc'));

      final restored = '${temp.path}/restored.classi';
      await service.restoreBackupFromBytes(
        bytes: bytes,
        destinationDatabasePath: restored,
      );
      final read = await AttachmentStore(
        restored,
      ).read(hash: stored.sha256, key: stored.key);
      expect(utf8.decode(read!), 'scan');
    });
  });

  group('AttachmentRepository', () {
    late AppDatabase database;
    late AttachmentRepository repository;
    late int groupId;
    late int studentId;

    setUp(() async {
      // The app opens libraries with foreign keys on (cipher_opener.dart);
      // files of a deleted group or student go with it through the cascade.
      database = AppDatabase.test(
        NativeDatabase.memory(
          setup: (db) => db.execute('PRAGMA foreign_keys = ON;'),
        ),
      );
      repository = AttachmentRepository(database);
      groupId = await GroupRepository(
        database,
      ).createGroup(name: '8a', gradeScale: defaultGradeScaleEntries);
      studentId = await database
          .into(database.studentsTable)
          .insert(
            StudentsTableCompanion.insert(
              firstName: 'Ada',
              lastName: 'Lovelace',
              groupId: groupId,
            ),
          );
    });

    tearDown(() => database.close());

    Future<int> add(
      String title,
      AttachmentScope scope, {
      List<String>? tags,
    }) => repository.add(
      title: title,
      fileName: '$title.pdf',
      sizeBytes: 1,
      fileSha256: 'hash-$title',
      fileKey: 'key',
      scope: scope,
      tags: tags ?? const [],
    );

    Future<List<String>> titles(AttachmentScope scope) async => [
      for (final a in await repository.watch(scope).first) a.title,
    ];

    test('each scope lists its own files', () async {
      final lessonDay = DateTime(2026, 11, 30, 9, 45);
      await add('general', const GeneralAttachments());
      await add('worksheet', GroupAttachments(groupId));
      await add('lesson', LessonAttachments(groupId, lessonDay));
      await add('scan', StudentAttachments(studentId));

      expect(await titles(const GeneralAttachments()), ['general']);
      expect(await titles(GroupAttachments(groupId)), ['lesson', 'worksheet']);
      expect(await titles(LessonAttachments(groupId, DateTime(2026, 11, 30))), [
        'lesson',
      ]);
      expect(
        await titles(LessonAttachments(groupId, DateTime(2026, 12, 1))),
        isEmpty,
      );
      expect(await titles(StudentAttachments(studentId)), ['scan']);
      expect(await repository.referencedDocumentHashes(), {
        'hash-general',
        'hash-worksheet',
        'hash-lesson',
        'hash-scan',
      });
    });

    test(
      'details are normalized and lessons only tie to group files',
      () async {
        final groupFile = await add('worksheet', GroupAttachments(groupId));
        await repository.updateDetails(
          (await repository.get(groupFile))!,
          title: '   ',
          note: '  ',
          tags: [' Unit 1 ', 'unit 1', '', 'Algebra'],
          lessonDate: DateTime(2026, 11, 30, 14),
        );
        final updated = (await repository.get(groupFile))!;
        expect(updated.title, 'worksheet.pdf');
        expect(updated.note, isNull);
        expect(attachmentTags(updated), ['Unit 1', 'Algebra']);
        expect(updated.lessonDate, DateTime(2026, 11, 30));
        expect(await repository.allTags(), ['Algebra', 'Unit 1']);

        final studentFile = await add('scan', StudentAttachments(studentId));
        await repository.updateDetails(
          (await repository.get(studentFile))!,
          title: 'Scan',
          note: null,
          tags: const [],
          lessonDate: DateTime(2026, 11, 30),
        );
        expect((await repository.get(studentFile))!.lessonDate, isNull);
      },
    );

    test('deleting a group removes its and its students\' files', () async {
      await add('general', const GeneralAttachments());
      await add('worksheet', GroupAttachments(groupId));
      await add('scan', StudentAttachments(studentId));
      await GroupRepository(database).deleteGroup(groupId);
      expect(await repository.referencedDocumentHashes(), {'hash-general'});
    });
  });

  test(
    'version 37 adds the attachments table to an existing library',
    () async {
      final path = '${temp.path}/v36.db';
      final database = AppDatabase.test(NativeDatabase(File(path)));
      await GroupRepository(
        database,
      ).createGroup(name: '8a', gradeScale: defaultGradeScaleEntries);
      await database.close();

      final raw = sqlite3.sqlite3.open(path);
      try {
        raw.execute('DROP TABLE attachments_table');
        raw.execute('PRAGMA user_version = 36');
      } finally {
        raw.close();
      }

      final migrated = AppDatabase.test(NativeDatabase(File(path)));
      addTearDown(migrated.close);
      final repository = AttachmentRepository(migrated);
      final group = await migrated.select(migrated.groupsTable).getSingle();
      await repository.add(
        title: 'worksheet',
        fileName: 'worksheet.pdf',
        sizeBytes: 1,
        fileSha256: 'hash',
        fileKey: 'key',
        scope: GroupAttachments(group.id),
      );
      expect(
        await repository.watch(GroupAttachments(group.id)).first,
        hasLength(1),
      );

      final triggers = await migrated
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'trigger' "
            "AND name = 'attachments_table_updated_at_trigger'",
          )
          .get();
      expect(triggers, hasLength(1));
      final indexes = await migrated
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND name LIKE 'idx_attachments%'",
          )
          .get();
      expect(indexes, hasLength(2));
    },
  );
}
