import 'dart:io';
import 'dart:typed_data';

import 'package:classi/core/database/app_database.dart';
import 'package:classi/core/security/biometric_service.dart';
import 'package:classi/core/security/key_service.dart';
import 'package:classi/core/security/security_preferences_service.dart';
import 'package:classi/core/session/app_session_controller.dart';
import 'package:classi/core/storage/database_path_service.dart';
import 'package:classi/core/storage/library_backup_preferences_service.dart';
import 'package:classi/core/storage/library_backup_service.dart';
import 'package:classi/core/storage/project_settings_store.dart';
import 'package:classi/core/sync/device_identity_service.dart';
import 'package:classi/core/sync/merge_service.dart';
import 'package:classi/core/sync/sync_base_store.dart';
import 'package:classi/features/groups/group_repository.dart';
import 'package:classi/features/reviews/lesson_review.dart';
import 'package:classi/features/reviews/lesson_review_repository.dart';
import 'package:classi/features/students/student_repository.dart';
import 'package:classi/shared/utils/formatting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webdav_client/webdav_client.dart' as webdav;

import 'support/in_memory_webdav_client.dart';

const _passphrase = 'geheim';
const _backup = '/klasse.classi-backup';

/// Two devices on one server, each a complete session with its own library.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;
  late InMemoryWebDavClient server;
  late _Device desktop;
  late _Device phone;

  // Creating a library derives several keys, so both devices are set up once
  // and every test starts from a copy.
  late Directory prepared;
  late Map<String, Uint8List> preparedServer;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    prepared = await Directory.systemTemp.createTemp('two-devices-prepared');
    temp = prepared;
    server = InMemoryWebDavClient();
    desktop = _Device('desktop', temp, server);
    phone = _Device('phone', temp, server);

    await desktop.session.initialize();
    await desktop.session.createDatabase(_passphrase);
    desktop.session.clearPendingRecoveryKey();
    await desktop.configure();
    final groupId = await GroupRepository(desktop.db)
        .createGroup(name: '7f', gradeScale: defaultGradeScaleEntries);
    await StudentRepository(desktop.db)
        .addStudent(groupId: groupId, firstName: 'Anna', lastName: 'A');
    await desktop.session.lock();

    await phone.session.initialize();
    await phone.configure();
    expect(
      await phone.session.restoreWebDavBackup(
        remotePath: _backup,
        destinationPath: phone.path,
        createNew: false,
      ),
      isNull,
    );
    await phone.configure();
    preparedServer = {...server.files};
    desktop.session.dispose();
    phone.session.dispose();
  });

  tearDownAll(() => prepared.delete(recursive: true));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    temp = await Directory.systemTemp.createTemp('two-devices');
    for (final entity in prepared.listSync(recursive: true)) {
      final target = entity.path.replaceFirst(prepared.path, temp.path);
      if (entity is Directory) {
        Directory(target).createSync(recursive: true);
      } else if (entity is File) {
        File(target).parent.createSync(recursive: true);
        entity.copySync(target);
      }
    }
    server = InMemoryWebDavClient()..files.addAll(preparedServer);
    for (final path in preparedServer.keys) {
      server.modified[path] = server.clock;
    }
    desktop = _Device('desktop', temp, server);
    phone = _Device('phone', temp, server);
    await desktop.session.initialize();
    await phone.session.initialize();
    await phone.unlock();
  });

  tearDown(() async {
    desktop.session.dispose();
    phone.session.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await temp.delete(recursive: true);
  });

  Future<void> addStudent(_Device device, String name) =>
      StudentRepository(device.db)
          .addStudent(groupId: 1, firstName: name, lastName: 'X');

  Future<List<String>> students(_Device device) async => [
    for (final student in await device.db.select(device.db.studentsTable).get())
      student.firstName,
  ];

  Future<void> review(_Device device) => LessonReviewRepository(device.db).save(
    groupId: 1,
    date: DateTime(2027, 1, 12),
    periodStart: 1,
    rating: LessonRating.good,
    progress: LessonProgress.done,
  );

  test('changes arrive on unlock, without a question', () async {
    await desktop.unlock();
    await addStudent(desktop, 'Ben');
    await desktop.session.lock();
    await phone.session.lock();

    await phone.unlock();

    expect(await students(phone), ['Anna', 'Ben']);
    expect(phone.session.hasPendingAutoImport, isFalse);
    expect(phone.session.webDavSyncStatus, WebDavSyncStatus.current);
  });

  test(
    'work on both devices is combined, also under the same number',
    () async {
      await desktop.unlock();
      await addStudent(desktop, 'Ben');
      await addStudent(phone, 'Cem');
      await review(phone);
      await desktop.session.lock();
      await phone.session.lock();
      await desktop.unlock();

      for (final device in [desktop, phone]) {
        if (device == phone) await phone.unlock();
        expect(await students(device), unorderedEquals(['Anna', 'Ben', 'Cem']));
        expect(
          await device.db.select(device.db.lessonReviewsTable).get(),
          hasLength(1),
        );
      }
      expect(
        server.backupNames.where(LibraryBackupService.isConflictBackupFileName),
        isEmpty,
      );
      expect(phone.session.takeStaleRoute(), isTrue);
      expect(desktop.session.takeStaleRoute(), isFalse);
    },
  );

  test('a library without changes is not uploaded again', () async {
    final before = server.files[_backup];
    await desktop.unlock();
    for (var i = 0; i < 2; i++) {
      await phone.session.lock();
      await phone.unlock();
      await desktop.session.lock();
      await desktop.unlock();
    }
    expect(server.files[_backup], same(before));
  });

  test('a merged library passes the integrity check', () async {
    _Keys.checksIntegrity = true;
    addTearDown(() => _Keys.checksIntegrity = false);
    await desktop.unlock();
    await addStudent(desktop, 'Ben');
    await desktop.session.lock();
    await addStudent(phone, 'Cem');
    await phone.session.lock();

    // A manifest that does not match the merged file would refuse this.
    expect(
      await _Keys().validateIntegrity(
        dbFile: File('${phone.path}/data.db'),
        passphrase: _passphrase,
        allowRepair: false,
      ),
      isTrue,
    );
    await phone.unlock();
    expect(await students(phone), hasLength(3));
  });

  test('taking changes in does not send them back', () async {
    await desktop.unlock();
    await addStudent(desktop, 'Ben');
    await desktop.session.lock();
    final uploaded = server.files[_backup];
    await phone.session.lock();
    await phone.unlock();
    await phone.session.lock();
    expect(server.files[_backup], same(uploaded));
  });

  test('with screens open, the merge waits and uploads nothing', () async {
    await desktop.unlock();
    await addStudent(desktop, 'Ben');
    await desktop.session.lock();
    final uploaded = server.files[_backup];
    await addStudent(phone, 'Cem');

    await phone.session.setLockOnBackground(false);
    await phone.session.handleAppBackgrounded();

    expect(await students(phone), ['Anna', 'Cem']);
    expect(server.files[_backup], same(uploaded));
    expect(phone.session.webDavSyncStatus, WebDavSyncStatus.behind);
    expect(phone.session.isPendingImportMergeable, isTrue);

    expect(await phone.session.exportNow(), isNull);
    expect(phone.session.status, AppSessionStatus.ready);
    expect(await students(phone), unorderedEquals(['Anna', 'Ben', 'Cem']));
    expect(server.files[_backup], isNot(same(uploaded)));
  });

  test('the same entry changed on both sides is asked about', () async {
    Future<void> rename(_Device device, String name) =>
        device.db.customStatement(
          "UPDATE students_table SET first_name = '$name' WHERE id = 1",
        );
    await desktop.unlock();
    await rename(desktop, 'Anne');
    await desktop.session.lock();
    await rename(phone, 'Annika');
    await addStudent(phone, 'Cem');
    await phone.session.lock();
    expect(phone.session.webDavSyncStatus, WebDavSyncStatus.conflict);
    await phone.unlock();

    expect(await students(phone), ['Annika', 'Cem'], reason: 'untouched');
    final conflict = phone.session.mergeConflicts.single;
    expect(conflict.fields.single.server, 'Anne');
    expect(phone.session.hasPendingSyncConflict, isTrue);

    expect(
      await phone.session.resolveMergeConflicts({
        conflict.key: MergeSide.thisDevice,
      }),
      isNull,
    );
    expect(phone.session.mergeConflicts, isEmpty);
    expect(phone.session.webDavSyncStatus, WebDavSyncStatus.current);
    await desktop.unlock();
    expect(await students(desktop), ['Annika', 'Cem']);
  });

  test('settings travel, the ones about the device do not', () async {
    await desktop.unlock();
    await desktop.settings.update((settings) {
      ProjectSettingsStore.setPath(settings, ['lists', 'sortField'], 'name');
      ProjectSettingsStore.setPath(settings, ['security', 'x'], 1);
      return settings;
    });
    await desktop.session.lock();
    await phone.session.lock();
    await phone.unlock();

    final settings = await phone.settings.read();
    expect(
      ProjectSettingsStore.stringAt(settings, ['lists', 'sortField']),
      'name',
    );
    expect(ProjectSettingsStore.intAt(settings, ['security', 'x']), null);
    expect(phone.session.librarySettingsVersion, 1);
  });

  test('without the common version the old choice is offered', () async {
    await SyncBaseStore.directoryFor(phone.path).delete(recursive: true);
    await desktop.unlock();
    await addStudent(desktop, 'Ben');
    await desktop.session.lock();
    await addStudent(phone, 'Cem');
    await phone.session.lock();

    expect(phone.session.webDavSyncStatus, WebDavSyncStatus.conflict);
    expect(phone.session.mergeConflicts, isEmpty);
    expect(
      server.backupNames.where(LibraryBackupService.isConflictBackupFileName),
      hasLength(1),
    );
  });

  test('a backup that cannot be read leaves the library alone', () async {
    await addStudent(phone, 'Cem');
    await phone.session.lock();
    await desktop.unlock();
    expect(await students(desktop), ['Anna', 'Cem']);
    await addStudent(desktop, 'Ben');
    // Another passphrase: the phone cannot open what the desktop uploads.
    expect(await desktop.session.changePassphrase(_passphrase, 'neu'), isTrue);
    await desktop.session.lock();

    await phone.unlock();
    expect(phone.session.status, AppSessionStatus.ready);
    expect(await students(phone), ['Anna', 'Cem']);
    expect(phone.session.isPendingImportMergeable, isFalse);
  });

  test('only the newest copies from before a merge are kept', () async {
    for (var i = 0; i < 5; i++) {
      await desktop.unlock();
      await addStudent(desktop, 'S$i');
      await desktop.session.lock();
      await phone.session.lock();
      await phone.unlock();
    }
    final copies = [
      for (final entity in Directory(phone.path).parent.listSync())
        if (entity.path.contains('.pre-sync-')) entity.path,
    ];
    expect(copies, hasLength(3));
  });
}

class _Device {
  _Device(String name, Directory temp, webdav.Client server)
    : path = '${temp.path}/$name/klasse.classi' {
    Directory('${temp.path}/$name').createSync(recursive: true);
    final paths = _Paths(path);
    settings = ProjectSettingsStore(databasePathService: paths);
    session = _Session(
      server,
      keyService: _Keys(),
      databasePathService: paths,
      securityPreferencesService: SecurityPreferencesService(
        projectSettingsStore: settings,
      ),
      libraryBackupPreferencesService: LibraryBackupPreferencesService(
        projectSettingsStore: settings,
      ),
      libraryBackupService: LibraryBackupService(),
      biometricService: BiometricService(),
      deviceIdentityService: _Identity(name),
    );
  }

  final String path;
  late final ProjectSettingsStore settings;
  late final _Session session;

  AppDatabase get db => session.database!;

  Future<void> configure() async {
    await session.setWebDavUrl('memory://');
    await session.setWebDavServerPath('/');
    await session.setWebDavAutoExportEnabled(true);
    await session.setWebDavAutoImportEnabled(true);
  }

  Future<void> unlock() async {
    expect(await session.unlock(_passphrase), isTrue);
    // Changes merged on unlock are uploaded in the background.
    while (session.isExporting) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
    while (session.isExporting) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }
}

class _Session extends AppSessionController {
  _Session(
    this._server, {
    required super.keyService,
    required super.databasePathService,
    required super.securityPreferencesService,
    required super.libraryBackupPreferencesService,
    required super.libraryBackupService,
    required super.biometricService,
    super.deviceIdentityService,
  });

  final webdav.Client _server;

  @override
  Future<webdav.Client?> createWebDavClient() async => _server;
}

class _Paths extends DatabasePathService {
  _Paths(this._path);

  String _path;

  @override
  Future<String> getCurrentDatabasePath() async => _path;

  @override
  Future<void> setDatabaseFilePath(String databasePath) async =>
      _path = databasePath;
}

class _Keys extends KeyService {
  /// Deriving a key takes about a second by design. The same input gives the
  /// same key, so the tests derive each one once.
  static final _derived = <String, Future<Object>>{};

  /// Whether the integrity manifest is really written and checked.
  static bool checksIntegrity = false;

  Future<T> _once<T extends Object>(
    String what,
    File dbFile,
    String passphrase,
    Future<T> Function() derive,
  ) async {
    final security = await metadataFileFor(dbFile).readAsString();
    return await _derived.putIfAbsent('$what|$passphrase|$security', derive)
        as T;
  }

  @override
  Future<bool> verifyPassphrase({
    required File dbFile,
    required String passphrase,
  }) => _once(
    'verify',
    dbFile,
    passphrase,
    () => super.verifyPassphrase(dbFile: dbFile, passphrase: passphrase),
  );

  @override
  Future<String> deriveDatabaseKey({
    required File dbFile,
    required String passphrase,
  }) => _once(
    'key',
    dbFile,
    passphrase,
    () => super.deriveDatabaseKey(dbFile: dbFile, passphrase: passphrase),
  );

  @override
  Future<bool> validateIntegrity({
    required File dbFile,
    String? passphrase,
    String? recoveryKey,
    required bool allowRepair,
  }) async =>
      !checksIntegrity ||
      await super.validateIntegrity(
        dbFile: dbFile,
        passphrase: passphrase,
        recoveryKey: recoveryKey,
        allowRepair: false,
      );

  @override
  Future<void> writeIntegrityManifest({
    required File dbFile,
    String? passphrase,
    String? recoveryKey,
  }) async {
    if (!checksIntegrity) return;
    await super.writeIntegrityManifest(
      dbFile: dbFile,
      passphrase: passphrase,
      recoveryKey: recoveryKey,
    );
  }

  @override
  Future<String?> getWebDavPassword(File dbFile) async => '';
}

class _Identity extends DeviceIdentityService {
  _Identity(this._name);

  final String _name;

  @override
  Future<String> getOrCreateDeviceId() async => _name;

  @override
  Future<String> deviceName() async => _name;
}
