import 'dart:io';
import 'dart:typed_data';

import 'package:classi/core/database/app_database.dart';
import 'package:classi/core/storage/library_backup_service.dart';
import 'package:classi/core/sync/merge_service.dart';
import 'package:classi/features/annotations/annotation_data.dart';
import 'package:classi/features/annotations/annotation_writer.dart';
import 'package:classi/features/annotations/board.dart';
import 'package:classi/features/annotations/ink.dart';
import 'package:classi/features/annotations/ink_export.dart';
import 'package:classi/features/attachments/data/attachment_repository.dart';
import 'package:classi/features/attachments/data/attachment_store.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  setUp(() async => root = await Directory.systemTemp.createTemp('ink-test'));
  tearDown(() => root.delete(recursive: true));

  test(
    'large drawings preserve page, points, alpha, width and board order',
    () async {
      final stroke = InkStroke(
        const Offset(2.5, 10),
        const Color(0x55ff0088),
        3.25,
      );
      for (var i = 0; i < 1050; i++) {
        stroke.points.add(Offset(i.toDouble(), i * .5));
      }
      final data = AnnotationData(
        pages: {
          2: [stroke],
        },
        boards: const [BoardTemplate.ruled, BoardTemplate.dotted],
      );
      final decoded = await AnnotationData.decode(await data.encode());
      expect(decoded.toJson(), data.toJson());
      expect(
        () => AnnotationData.fromJson({'version': 3}),
        throwsFormatException,
      );
    },
  );

  test(
    'v39 migration retains originals, copies survive deletion and reject stale edits',
    () async {
      final path = '${root.path}/db';
      final db = AppDatabase.test(NativeDatabase(File(path)));
      final store = AttachmentStore(path);
      final bytes = Uint8List.fromList([1, 2, 3]);
      final file = await store.put(bytes);
      const scope = GeneralAttachments();
      final id = await AttachmentRepository(db).add(
        title: 'Paper',
        fileName: 'Paper.pdf',
        sizeBytes: 3,
        fileSha256: file.sha256,
        fileKey: file.key,
        scope: scope,
      );
      await db.close();
      final raw = sqlite3.sqlite3.open(path);
      raw.execute('ALTER TABLE attachments_table DROP COLUMN annotations_json');
      raw.execute('PRAGMA user_version=39');
      raw.close();
      final migrated = AppDatabase.test(NativeDatabase(File(path)));
      addTearDown(migrated.close);
      final repository = AttachmentRepository(migrated);
      final original = (await repository.get(id))!;
      expect(original.annotationsJson, isNull);
      AnnotationWriter editor(Attachment source) => AnnotationWriter(
        repository: repository,
        store: store,
        scope: scope,
        source: source,
        title: 'Editable',
        bytes: bytes,
      );
      final writer = editor(original);
      await writer.save('v1');
      expect((await repository.get(id))!.annotationsJson, isNull);
      final copy = (await repository.watch(scope).first).firstWhere(
        (a) => a.id != id,
      );
      final stale = editor(copy);
      await writer.save('v2');
      await expectLater(stale.save('v3'), throwsA(isA<AnnotationConflict>()));
      await repository.delete(id);
      expect(await repository.referencedDocumentHashes(), {file.sha256});
      final updated = (await repository.get(copy.id))!;
      expect(updated.annotationsJson, 'v2');
      expect(
        await store.read(hash: updated.fileSha256, key: updated.fileKey),
        bytes,
      );
      await repository.delete(copy.id);
      expect(await repository.referencedDocumentHashes(), isEmpty);
    },
  );

  test(
    'restoring a library preserves the board, appended pages and editable ink',
    () async {
      Pdfrx.cacheDirectoryPath = root.path;
      await pdfrxFlutterInitialize();
      final library = '${root.path}/lesson.classi';
      await Directory(library).create();
      await File('$library/data.db.security.json').writeAsString('security');
      final db = AppDatabase.test(NativeDatabase(File('$library/data.db')));
      final repository = AttachmentRepository(db);
      final store = AttachmentStore(library);
      const scope = GeneralAttachments();
      final bytes = await boardPdf(BoardTemplate.blank);
      final writer = AnnotationWriter(
        repository: repository,
        store: store,
        scope: scope,
        source: null,
        title: 'Board',
        bytes: bytes,
      );
      final data = AnnotationData(
        pages: {
          2: [InkStroke(const Offset(500, 250), Colors.black, 40)],
        },
        boards: const [BoardTemplate.blank],
      );
      await writer.save(await data.encode());
      await db.close();
      final backup = LibraryBackupService();
      final restored = '${root.path}/restored.classi';
      await backup.restoreBackupFromBytes(
        bytes: await backup.buildBackupArchive(library),
        destinationDatabasePath: restored,
      );
      final reopened = AppDatabase.test(
        NativeDatabase(File('$restored/data.db')),
      );
      addTearDown(reopened.close);
      final copy = (await AttachmentRepository(
        reopened,
      ).watch(scope).first).single;
      final source = await AttachmentStore(
        restored,
      ).read(hash: copy.fileSha256, key: copy.fileKey);
      final result = await exportSavedAnnotations(
        source!,
        await AnnotationData.decode(copy.annotationsJson!),
        isPdf: true,
        cancelled: () => false,
      );
      final pdf = await PdfDocument.openData(result);
      addTearDown(pdf.dispose);
      expect(pdf.pages, hasLength(2));
      for (final page in pdf.pages) {
        final image = (await page.render())!;
        expect(
          image.pixels[4 * (200 * 800 + 400)],
          page.pageNumber == 1 ? 255 : 0,
        );
        image.dispose();
      }
    },
  );

  test(
    'concurrent drawings raise a conflict even with different timestamps',
    () async {
      String snapshot(String name, int timestamp) {
        final path = '${root.path}/$name.db';
        final db = sqlite3.sqlite3.open(path);
        db.execute(
          'CREATE TABLE attachments_table(id INTEGER PRIMARY KEY, annotations_json TEXT, updated_at INTEGER)',
        );
        db.execute('INSERT INTO attachments_table VALUES (1, ?, ?)', [
          name,
          timestamp,
        ]);
        db.close();
        return path;
      }

      final local = snapshot('local', 2);
      final result = await MergeService().merge(
        basePath: snapshot('base', 1),
        localPath: local,
        remotePath: snapshot('remote', 3),
        baseKey: null,
        localKey: null,
        remoteKey: null,
      );
      expect(result.conflicts.single.tableName, 'attachments_table');
      final db = sqlite3.sqlite3.open(local);
      addTearDown(db.close);
      expect(
        db
            .select('SELECT annotations_json FROM attachments_table')
            .single['annotations_json'],
        'local',
      );
    },
  );
}
