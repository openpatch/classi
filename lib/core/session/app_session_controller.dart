import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'package:webdav_client/webdav_client.dart' as webdav;

import '../database/app_database.dart';
import '../database/library_seed.dart';
import '../database/schema_version_probe.dart';
import '../../features/exams/typst/typst_settings.dart';
import '../../features/materials/material_settings.dart';
import '../security/biometric_service.dart';
import '../security/key_service.dart';
import '../security/security_preferences_service.dart';
import '../storage/database_path_service.dart';
import '../storage/library_backup_preferences_service.dart';
import '../storage/library_backup_service.dart';
import '../sync/conflict_diff_service.dart';
import '../sync/device_identity_service.dart';
import '../sync/library_sync_service.dart';
import '../sync/merge_service.dart';

enum AppSessionStatus { loading, needsSetup, locked, ready, error }

/// Default backoff schedule for sync retries after a transient export
/// failure (busy lock or network error).
const List<Duration> _defaultSyncRetryDelays = [
  Duration(seconds: 5),
  Duration(seconds: 15),
  Duration(seconds: 60),
  Duration(minutes: 5),
];

enum AppSessionErrorCode {
  generic('generic_error'),
  errorLoadingDatabase('error_loading_database'),
  invalidPassphrase('invalid_passphrase'),
  integrityCheckFailed('integrity_check_failed'),
  invalidRecoveryKey('invalid_recovery_key'),
  recoveryNotAvailable('recovery_not_available');

  const AppSessionErrorCode(this.translationKey);

  final String translationKey;
}

/// The raw failure behind an [AppSessionErrorCode], kept so the error screen
/// can offer to send it instead of leaving a dead end.
class AppSessionErrorDetails {
  const AppSessionErrorDetails({
    required this.operation,
    required this.error,
    required this.stackTrace,
    required this.occurredAt,
  });

  /// What the session was doing, e.g. `open the library`.
  final String operation;
  final Object error;
  final StackTrace stackTrace;
  final DateTime occurredAt;
}

enum WebDavSyncStatus {
  notConfigured('webdav_sync_not_configured'),
  disabled('webdav_sync_disabled'),
  checking('webdav_sync_checking'),
  current('webdav_sync_current'),
  behind('webdav_sync_behind'),

  /// This device's changes are parked in a `_CONFLICT_` copy on the server
  /// because another device had moved the canonical backup on. Sticks until
  /// the user resolves it — see [AppSessionController.pendingConflict].
  conflict('webdav_sync_conflict'),
  offline('webdav_sync_offline');

  const WebDavSyncStatus(this.translationKey);

  final String translationKey;
}

class AppSessionController extends ChangeNotifier {
  AppSessionController({
    required this._keyService,
    required this._databasePathService,
    required this._securityPreferencesService,
    required this._libraryBackupPreferencesService,
    required this._libraryBackupService,
    required this._biometricService,
    DeviceIdentityService? deviceIdentityService,
    this._librarySyncService = const LibrarySyncService(),
    this._periodicExportInterval = const Duration(minutes: 10),
    this._syncRetryDelays = _defaultSyncRetryDelays,
  }) : _deviceIdentityService =
           deviceIdentityService ?? DeviceIdentityService();

  final KeyService _keyService;
  final DatabasePathService _databasePathService;
  final SecurityPreferencesService _securityPreferencesService;
  final LibraryBackupPreferencesService _libraryBackupPreferencesService;
  final LibraryBackupService _libraryBackupService;
  final BiometricService _biometricService;
  final DeviceIdentityService _deviceIdentityService;
  final LibrarySyncService _librarySyncService;

  AppDatabase? _database;
  String? _databasePath;
  AppSessionStatus _status = AppSessionStatus.loading;
  AppSessionErrorCode? _errorCode;
  AppSessionErrorDetails? _errorDetails;
  DateTime? _openedAt;
  bool _isBusy = false;
  bool _disposed = false;
  bool _integrityWarning = false;
  bool _lockOnBackground = true;
  int _backgroundLockSuspendCount = 0;
  bool _biometricEnabled = false;
  Duration _inactivityTimeout =
      SecurityPreferencesService.defaultInactivityTimeout;
  Timer? _inactivityTimer;
  Duration _backgroundLockGrace =
      SecurityPreferencesService.defaultBackgroundLockGrace;
  Timer? _backgroundLockTimer;
  DateTime? _backgroundedAt;

  /// How often to opportunistically re-export while the app is open and
  /// unlocked, independent of backgrounding.
  ///
  /// The background/lock-triggered export (see [handleAppBackgrounded]) is
  /// not reliable on every platform: on Android the OS can suspend the
  /// process shortly after it's backgrounded, cutting off the in-flight
  /// export before it finishes, whereas desktop platforms keep running
  /// normally when unfocused. This periodic timer runs entirely in the
  /// foreground, so it works the same way everywhere, and bounds how stale
  /// the WebDAV backup can get even when a background export never
  /// completes.
  final Duration _periodicExportInterval;
  final List<Duration> _syncRetryDelays;
  Timer? _periodicExportTimer;
  Timer? _syncRetryTimer;
  int _syncRetryAttempt = 0;
  String? _currentPassphrase;
  String? _currentDatabaseKey;
  String? _pendingRecoveryKey;
  bool _webDavAutoExportEnabled = false;
  bool _webDavAutoImportEnabled = false;
  String? _webDavUrl;
  String? _webDavUsername;
  String? _webDavServerPath;
  int _webDavMaxVersions = LibraryBackupPreferencesService.defaultMaxVersions;
  bool _pendingWebDavImport = false;
  DateTime? _pendingImportRemoteModifiedAt;
  String? _pendingImportDeviceName;
  String? _pendingImportRemoteRevision;
  bool _pendingImportMergeable = false;
  List<MergeConflict> _mergeConflicts = const [];

  /// A server version the merge has already failed on. Trying it again on
  /// every sync would not help, so the user decides about it instead.
  String? _unmergeableRevision;
  int _librarySettingsVersion = 0;
  bool _routeMayBeStale = false;
  bool _hasPendingSyncConflict = false;
  String? _pendingConflictDeviceName;
  DateTime? _lastExportedAt;
  DateTime? _lastImportedAt;
  String? _lastKnownRevision;
  bool _isExporting = false;
  bool _isBlockingExport = false;
  WebDavSyncStatus _webDavSyncStatus = WebDavSyncStatus.notConfigured;
  Future<void>? _pendingLockCleanup;
  String? _lastBackupMessageCode;
  bool _lastBackupMessageIsError = false;

  AppSessionStatus get status => _status;
  AppDatabase? get database => _database;
  String? get databasePath => _databasePath;
  AppSessionErrorCode? get errorCode => _errorCode;
  String? get errorMessage => _errorCode?.translationKey;

  /// The last unexpected failure, for the "report this error" action.
  AppSessionErrorDetails? get errorDetails => _errorDetails;

  /// `true` when `PRAGMA quick_check` reported damage while opening.
  ///
  /// Advisory only — the library still opens. The UI surfaces it so a teacher
  /// can restore a backup before the damage spreads.
  bool get hasIntegrityWarning => _integrityWarning;
  bool get lockOnBackground => _lockOnBackground;
  bool get biometricEnabled => _biometricEnabled;
  Duration get inactivityTimeout => _inactivityTimeout;

  /// How long the app may be in the background before locking on return.
  ///
  /// Only meaningful while [lockOnBackground] is on. [Duration.zero] locks the
  /// moment the app goes away.
  Duration get backgroundLockGrace => _backgroundLockGrace;
  String? get pendingRecoveryKey => _pendingRecoveryKey;
  bool get webDavAutoExportEnabled => _webDavAutoExportEnabled;
  bool get webDavAutoImportEnabled => _webDavAutoImportEnabled;
  String? get webDavUrl => _webDavUrl;
  String? get webDavUsername => _webDavUsername;
  String? get webDavServerPath => _webDavServerPath;
  int get webDavMaxVersions => _webDavMaxVersions;
  bool get isWebDavConfigured => _webDavUrl != null && _webDavUrl!.isNotEmpty;
  bool get hasPendingAutoImport => _pendingWebDavImport;

  /// The server mTime of the remote backup that triggered the pending import
  /// prompt, or `null` when no import is pending.
  DateTime? get pendingImportRemoteModifiedAt => _pendingImportRemoteModifiedAt;

  /// The device that uploaded the pending remote backup, or `null` when no
  /// import is pending or the uploading device could not be determined.
  String? get pendingImportDeviceName => _pendingImportDeviceName;

  /// Whether the pending import will be merged on its own, the next time the
  /// library is locked, unlocked or synced by hand.
  bool get isPendingImportMergeable => _pendingImportMergeable;

  /// Entries both devices changed, waiting for a decision. While there are
  /// any, neither side's changes are written to the other.
  List<MergeConflict> get mergeConflicts => _mergeConflicts;

  /// Counts up when a merge changed the library's settings on disk.
  int get librarySettingsVersion => _librarySettingsVersion;

  /// Whether a merge gave a group, student, list or exam another number, so
  /// that a remembered location may now name a different one. Resets itself.
  bool takeStaleRoute() {
    final stale = _routeMayBeStale;
    _routeMayBeStale = false;
    return stale;
  }

  /// Whether this library has an unresolved sync conflict on the server.
  ///
  /// True on *both* sides of a conflict: the device that parked its changes
  /// in the `_CONFLICT_` copy, and any other device that finds that copy
  /// while checking sync status. A conflict never clears itself, so this
  /// stays set until the user picks a side in `BackupConflictScreen`.
  bool get hasPendingSyncConflict => _hasPendingSyncConflict;

  /// The device holding the other side of the pending conflict, if known.
  String? get pendingConflictDeviceName => _pendingConflictDeviceName;

  DateTime? get lastExportedAt => _lastExportedAt;
  DateTime? get lastImportedAt => _lastImportedAt;

  /// The revision token this device last synced (via export or import), or
  /// `null` before the first sync. Used to detect conflicting changes from
  /// another device on the next export.
  String? get lastKnownRevision => _lastKnownRevision;
  bool get isExporting => _isExporting;

  /// Whether an export the user is standing in front of is running.
  ///
  /// The saves the app makes on its own — the periodic one and the one on the
  /// way to the background — deliberately leave this `false`. A backup that
  /// lands a few seconds later is a much smaller problem than a teacher whose
  /// app stops taking taps in the middle of a lesson, and the upload works off
  /// a snapshot taken up front, so what happens on screen meanwhile cannot
  /// spoil it.
  bool get isBlockingExport => _isBlockingExport;
  WebDavSyncStatus get webDavSyncStatus => _webDavSyncStatus;
  String? get lastBackupMessageCode => _lastBackupMessageCode;
  bool get lastBackupMessageIsError => _lastBackupMessageIsError;
  bool get hasPendingRecoveryKey => _pendingRecoveryKey != null;
  bool get isRecoveryKeyHandoffActive =>
      _status == AppSessionStatus.ready && hasPendingRecoveryKey;

  Future<void> initialize() async {
    if (_isBusy) {
      return;
    }

    _isBusy = true;
    _beginLoading();

    try {
      await _refreshDatabasePath();
      await _loadSecurityPreferences();
      await _loadBackupPreferences();
      await _resolveCurrentDatabaseState();
    } catch (error, stackTrace) {
      await _handleFatalError(
        operation: 'initialize session',
        error: error,
        stackTrace: stackTrace,
        errorCode: AppSessionErrorCode.errorLoadingDatabase,
      );
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> createDatabase(String passphrase) async {
    final dbFile = await _databasePathService.getDatabaseFile();
    final bootstrapResult = await _keyService.bootstrapSecurity(
      dbFile: dbFile,
      passphrase: passphrase,
    );
    await _openDatabase(passphrase);
    if (_biometricEnabled) {
      await _keyService.saveBiometricPassphrase(dbFile, passphrase);
    }
    _pendingRecoveryKey = bootstrapResult.recoveryKey;
    _pendingWebDavImport = false;
    _errorCode = null;
    _status = AppSessionStatus.ready;
    notifyListeners();
    return bootstrapResult.recoveryKey;
  }

  Future<bool> unlock(String passphrase) async {
    await _waitForPendingLockCleanup();
    if (_isBusy) {
      return false;
    }

    _isBusy = true;
    _status = AppSessionStatus.loading;
    _errorCode = null;
    notifyListeners();

    try {
      final dbFile = await _databasePathService.getDatabaseFile();
      final validPassphrase = await _keyService.verifyPassphrase(
        dbFile: dbFile,
        passphrase: passphrase,
      );
      if (!validPassphrase) {
        _setLockedError(AppSessionErrorCode.invalidPassphrase);
        return false;
      }

      final allowRepair = await _securityPreferencesService.wasSessionDirty();
      final integrityValid = await _keyService.validateIntegrity(
        dbFile: dbFile,
        passphrase: passphrase,
        allowRepair: allowRepair,
      );
      if (!integrityValid) {
        final repaired = await _repairIntegrityAfterOpen(
          dbFile: dbFile,
          passphrase: passphrase,
        );
        if (!repaired) {
          await _closeDatabase();
          _setLockedError(AppSessionErrorCode.integrityCheckFailed);
          return false;
        }
      }

      if (_database == null) {
        await _openDatabase(passphrase);
      }
      await _keyService.writeIntegrityManifest(
        dbFile: dbFile,
        passphrase: passphrase,
      );
      await _securityPreferencesService.setSessionDirty(true);
      if (_biometricEnabled) {
        await _keyService.saveBiometricPassphrase(dbFile, passphrase);
      }
      final hasMerged = await _mergeOnUnlock();
      _status = AppSessionStatus.ready;
      _resetInactivityTimer();
      _startPeriodicExportTimerIfNeeded();
      if (hasMerged) unawaited(_flushAndAutoExport());
      return true;
    } catch (error, stackTrace) {
      await _handleFatalError(
        operation: 'unlock database',
        error: error,
        stackTrace: stackTrace,
        errorCode: AppSessionErrorCode.errorLoadingDatabase,
      );
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> _repairIntegrityAfterOpen({
    required File dbFile,
    required String passphrase,
  }) async {
    try {
      await _openDatabase(passphrase);
      await _keyService.writeIntegrityManifest(
        dbFile: dbFile,
        passphrase: passphrase,
      );
      return true;
    } catch (error, stackTrace) {
      _logUnexpectedError(
        operation: 'repair integrity after open',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<void> lock() async {
    if (isRecoveryKeyHandoffActive) {
      return;
    }
    if (_status != AppSessionStatus.ready || _isExporting || _isBusy) {
      return;
    }

    _cancelInactivityTimer();
    _isBusy = true;
    _errorCode = null;
    _isExporting = true;
    // Locking ends with the library closed, so there is nothing useful left to
    // do on screen while this runs.
    _isBlockingExport = true;
    notifyListeners();
    try {
      await _persistOpenDatabaseState(
        markSessionClean: true,
        closeDatabaseAfterSnapshot: false,
      );
    } catch (error, stackTrace) {
      _logUnexpectedError(
        operation: 'persist database state on lock',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      final databaseToClose = _detachDatabase();
      _status = AppSessionStatus.locked;
      _isExporting = false;
      _isBlockingExport = false;
      final cleanupFuture = _runPendingLockCleanup(databaseToClose);
      _pendingLockCleanup = cleanupFuture;
      _isBusy = false;
      notifyListeners();
      await cleanupFuture;
    }
  }

  Future<void> handleAppResumed() async {
    if (_status == AppSessionStatus.ready) {
      // Coming back after more than the grace period is the same as having
      // been locked while away; there is nothing to refresh in that case.
      if (await _lockIfGraceExpired()) return;
      await refreshIfChanged();
      // Whether or not the library was reopened, the screens that were left
      // standing while the app was away may have missed the updates behind
      // them. Re-running their queries is far cheaper than a teacher
      // wondering why the plan they just edited will not budge.
      _database?.refreshAllStreams();
      _resetInactivityTimer();
      _startPeriodicExportTimerIfNeeded();
    }
  }

  /// Temporarily prevents the app from locking when it goes to the background.
  ///
  /// Call this before opening a system dialog (e.g. file picker) that causes
  /// the Flutter app to transition to the paused lifecycle state. Always pair
  /// with [resumeBackgroundLock] in a try/finally block.
  ///
  /// Calls are reference-counted, so nested suspend/resume pairs are safe.
  void suspendBackgroundLock() {
    _backgroundLockSuspendCount++;
  }

  /// Re-enables background locking after a call to [suspendBackgroundLock].
  void resumeBackgroundLock() {
    if (_backgroundLockSuspendCount > 0) {
      _backgroundLockSuspendCount--;
    }
  }

  Future<void> handleAppBackgrounded() async {
    if (_status != AppSessionStatus.ready || _isExporting) {
      return;
    }

    if (hasPendingRecoveryKey || _backgroundLockSuspendCount > 0) {
      _cancelInactivityTimer();
      return;
    }

    if (_lockOnBackground) {
      if (_backgroundLockGrace <= Duration.zero) {
        await lock();
        return;
      }
      // Locking is put off, saving is not: the library is checkpointed and
      // backed up right away, so nothing is riding on the app coming back.
      _cancelInactivityTimer();
      _startBackgroundLockGrace();
      await _flushAndAutoExport();
      return;
    }

    _cancelInactivityTimer();
    await _flushAndAutoExport();
  }

  /// Arms the delayed lock for an app that just went into the background.
  ///
  /// The timer only does its job where the app keeps running while it is out
  /// of sight, such as on a desktop. A phone freezes the process, so the
  /// timestamp is what actually decides: [_lockIfGraceExpired] measures how
  /// long the app was away when it comes back.
  void _startBackgroundLockGrace() {
    _backgroundedAt = DateTime.now();
    _backgroundLockTimer?.cancel();
    _backgroundLockTimer = Timer(
      _backgroundLockGrace,
      () => unawaited(_lockAfterGrace()),
    );
  }

  Future<void> _lockAfterGrace() async {
    _backgroundLockTimer = null;
    await lock();
    // [lock] steps aside while a save or another transition is in flight. The
    // app is still unlocked and still out of sight, so come back for it rather
    // than leaving it open on a desk.
    if (_status == AppSessionStatus.ready && _backgroundedAt != null) {
      _backgroundLockTimer = Timer(
        const Duration(seconds: 5),
        () => unawaited(_lockAfterGrace()),
      );
    }
  }

  void _cancelBackgroundLockGrace() {
    _backgroundLockTimer?.cancel();
    _backgroundLockTimer = null;
    _backgroundedAt = null;
  }

  /// Locks when the app was away for longer than [backgroundLockGrace].
  ///
  /// Returns whether it locked.
  Future<bool> _lockIfGraceExpired() async {
    final leftAt = _backgroundedAt;
    _cancelBackgroundLockGrace();
    if (leftAt == null || !_lockOnBackground) {
      return false;
    }
    if (DateTime.now().difference(leftAt) < _backgroundLockGrace) {
      return false;
    }
    await lock();
    return true;
  }

  void registerActivity() {
    if (_status != AppSessionStatus.ready) {
      return;
    }
    _resetInactivityTimer();
    _startPeriodicExportTimerIfNeeded();
  }

  Future<void> refreshIfChanged() async {
    if (_database == null || _status != AppSessionStatus.ready) {
      return;
    }

    final file = File(_database!.databasePath);
    if (!await file.exists()) {
      return;
    }

    final modified = await file.lastModified();
    final previous = _openedAt;
    final unchanged = previous != null && modified.isAtSameMomentAs(previous);
    if (unchanged && await _isDatabaseResponsive()) {
      return;
    }

    final passphrase = _currentPassphrase;
    if (passphrase == null) {
      return;
    }

    try {
      await _openDatabase(passphrase);
    } on Object catch (error, stackTrace) {
      // A failed reopen leaves the session claiming to be ready with no
      // library behind it, and it cannot try again: closing cleared the
      // passphrase. Every screen would keep its dead streams and every edit
      // would fail until the app is restarted. The lock screen is a worse
      // place to be than a working library, but it is one the teacher can get
      // out of.
      _logUnexpectedError(
        operation: 'reopen the library',
        error: error,
        stackTrace: stackTrace,
      );
      await _closeDatabase();
      _setLockedError(AppSessionErrorCode.errorLoadingDatabase);
      notifyListeners();
      return;
    }
    // Reopening replaces the handle and closes the old one. Everything that
    // resolved a repository or opened a query stream is still holding that
    // closed handle, and its streams simply stop emitting — the screen freezes
    // on its last snapshot instead of showing an error. Announce the swap so
    // they rebuild against the database that is actually open.
    notifyListeners();
  }

  /// Whether the open library still answers queries.
  ///
  /// A changed timestamp is not the only reason a session can end up on a
  /// handle it cannot use — one can also stop working on its own, closed
  /// underneath us or left behind by a half-finished swap. Drift streams that
  /// hang off such a handle go quiet rather than fail, so the screen freezes
  /// on its last snapshot and edits appear to do nothing until the app is
  /// restarted. Coming back to the app is the moment to catch that.
  Future<bool> _isDatabaseResponsive() async {
    final database = _database;
    if (database == null) {
      return false;
    }
    try {
      await database.customSelect('SELECT 1').getSingle();
      return true;
    } on Object catch (error, stackTrace) {
      developer.log(
        'The open library stopped answering; reopening it.',
        name: 'classi.session',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  /// Records the library's timestamp as one the app itself produced.
  ///
  /// [refreshIfChanged] reopens the library when its file is newer than the
  /// moment it was opened. Without this, the app's own writes make it look
  /// like an outside change and every single resume tears down the open
  /// handle, every repository and every query stream — for nothing.
  Future<void> _rememberLibraryTimestamp() async {
    _openedAt = await _database?.lastModified() ?? _openedAt;
  }

  Future<void> moveDatabaseTo(String folderPath) async {
    final passphrase = _currentPassphrase;
    if (passphrase == null || _database == null) {
      return;
    }

    final currentDbFile = await _databasePathService.getDatabaseFile();
    final biometricPassphrase = await _keyService.getBiometricPassphrase(
      currentDbFile,
    );
    final webDavPassword = await _keyService.getWebDavPassword(currentDbFile);

    _status = AppSessionStatus.loading;
    notifyListeners();

    await _persistOpenDatabaseState(markSessionClean: true);
    await _databasePathService.moveTo(folderPath);
    await _refreshDatabasePath();
    final nextDbFile = await _databasePathService.getDatabaseFile();
    if (biometricPassphrase != null) {
      await _keyService.saveBiometricPassphrase(
        nextDbFile,
        biometricPassphrase,
      );
      await _keyService.clearBiometricPassphrase(currentDbFile);
    }
    if (webDavPassword != null) {
      await _keyService.setWebDavPassword(nextDbFile, webDavPassword);
      await _keyService.clearWebDavPassword(currentDbFile);
    }
    await _openDatabase(passphrase);
    await _loadSecurityPreferences();
    await _loadBackupPreferences();
    _status = AppSessionStatus.ready;
    notifyListeners();
  }

  Future<bool> changePassphrase(
    String currentPassphrase,
    String newPassphrase,
  ) async {
    final database = _database;
    if (database == null) {
      return false;
    }

    final dbFile = await _databasePathService.getDatabaseFile();
    final validPassphrase = await _keyService.verifyPassphrase(
      dbFile: dbFile,
      passphrase: currentPassphrase,
    );
    if (!validPassphrase) {
      return false;
    }

    final newDatabaseKey = await _keyService.rotateSecurity(
      dbFile: dbFile,
      currentPassphrase: currentPassphrase,
      newPassphrase: newPassphrase,
    );
    final escapedDatabaseKey = newDatabaseKey.replaceAll("'", "''");
    await database.customStatement("PRAGMA rekey = '$escapedDatabaseKey';");
    _currentPassphrase = newPassphrase;
    _currentDatabaseKey = newDatabaseKey;
    await database.checkpointAndTruncate();
    await _keyService.writeIntegrityManifest(
      dbFile: dbFile,
      passphrase: newPassphrase,
    );
    await _securityPreferencesService.setSessionDirty(true);
    if (_biometricEnabled) {
      await _keyService.saveBiometricPassphrase(dbFile, newPassphrase);
    }
    return true;
  }

  Future<String> currentFolderPath() =>
      _databasePathService.getCurrentFolderPath();

  Future<String> currentDatabasePath() =>
      _databasePathService.getCurrentDatabasePath();

  /// Updates the stored database path without opening or creating the database.
  ///
  /// Call this before [createDatabase] to change where the new database will
  /// be written.
  Future<void> setNewDatabasePath(String path) async {
    await _databasePathService.setDatabaseFilePath(path);
    await _refreshDatabasePath();
    notifyListeners();
  }

  Future<bool> supportsRecovery() async {
    final dbFile = await _databasePathService.getDatabaseFile();
    return _keyService.hasRecoveryKey(dbFile);
  }

  Future<List<String>> sidecarPaths() async {
    return _databasePathService.sidecarPaths();
  }

  Future<String?> selectDatabase(
    String databasePath, {
    required bool createNew,
    bool overwrite = false,
  }) async {
    if (_isBusy) {
      return 'database_busy';
    }

    final targetExists = await _databasePathService.databasePathExists(
      databasePath,
    );
    if (createNew && targetExists && !overwrite) {
      return 'database_already_exists';
    }
    if (!createNew && !targetExists) {
      return 'database_not_found';
    }

    if (createNew && targetExists && overwrite) {
      if (DatabasePathService.isPackagePath(databasePath)) {
        await Directory(databasePath).delete(recursive: true);
      } else {
        for (final path in DatabasePathService.artifactPathsFor(databasePath)) {
          final file = File(path);
          if (await file.exists()) await file.delete();
        }
      }
    }

    _isBusy = true;
    _beginLoading();

    try {
      await _loadSecurityPreferences();
      await _loadBackupPreferences();
      await _persistOpenDatabaseState(markSessionClean: true);
      await _databasePathService.setDatabaseFilePath(databasePath);
      await _refreshDatabasePath();
      await _loadSecurityPreferences();
      await _loadBackupPreferences();
      await _resolveCurrentDatabaseState();
      return null;
    } catch (error, stackTrace) {
      await _handleFatalError(
        operation: 'select database',
        error: error,
        stackTrace: stackTrace,
        errorCode: AppSessionErrorCode.errorLoadingDatabase,
      );
      return AppSessionErrorCode.errorLoadingDatabase.translationKey;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> setLockOnBackground(bool value) async {
    _lockOnBackground = value;
    await _securityPreferencesService.setLockOnBackground(value);
    notifyListeners();
  }

  Future<void> setInactivityTimeout(Duration value) async {
    _inactivityTimeout = value;
    await _securityPreferencesService.setInactivityTimeout(value);
    _resetInactivityTimer();
    notifyListeners();
  }

  Future<void> setBackgroundLockGrace(Duration value) async {
    _backgroundLockGrace = value;
    await _securityPreferencesService.setBackgroundLockGrace(value);
    notifyListeners();
  }

  /// Returns `true` when biometric hardware is present and at least one
  /// credential is enrolled on this device.
  Future<bool> isBiometricAvailable() => _biometricService.isAvailable();

  /// Enables or disables biometric unlock.
  ///
  /// When disabling, the stored biometric passphrase is erased from secure
  /// storage.  When enabling, the passphrase is saved the next time the user
  /// unlocks successfully with their passphrase.
  Future<void> setBiometricEnabled(bool value) async {
    _biometricEnabled = value;
    await _securityPreferencesService.setBiometricEnabled(value);
    if (!value) {
      final dbFile = await _databasePathService.getDatabaseFile();
      await _keyService.clearBiometricPassphrase(dbFile);
    }
    notifyListeners();
  }

  /// Presents the system biometric prompt and, on success, retrieves the
  /// stored passphrase and unlocks the database.
  ///
  /// Returns `true` on success, `false` when authentication failed or the
  /// biometric passphrase has not been stored yet.
  Future<bool> unlockWithBiometrics({required String localizedReason}) async {
    if (!_biometricEnabled) return false;

    final authenticated = await _biometricService.authenticate(
      localizedReason: localizedReason,
    );
    if (!authenticated) return false;

    final dbFile = await _databasePathService.getDatabaseFile();
    final passphrase = await _keyService.getBiometricPassphrase(dbFile);
    if (passphrase == null) return false;

    return unlock(passphrase);
  }

  Future<void> setWebDavUrl(String? url) async {
    _webDavUrl = (url == null || url.trim().isEmpty) ? null : url.trim();
    await _libraryBackupPreferencesService.setWebDavUrl(_webDavUrl);
    if (_webDavUrl == null) {
      _cancelPeriodicExportTimer();
      _cancelSyncRetry();
    } else {
      _startPeriodicExportTimerIfNeeded();
    }
    notifyListeners();
  }

  Future<void> setWebDavUsername(String? username) async {
    _webDavUsername = (username == null || username.trim().isEmpty)
        ? null
        : username.trim();
    await _libraryBackupPreferencesService.setWebDavUsername(_webDavUsername);
    notifyListeners();
  }

  Future<void> setWebDavPassword(String? password) async {
    final dbFile = await _databasePathService.getDatabaseFile();
    if (password == null || password.isEmpty) {
      await _keyService.clearWebDavPassword(dbFile);
    } else {
      await _keyService.setWebDavPassword(dbFile, password);
    }
  }

  Future<void> setWebDavServerPath(String? path) async {
    _webDavServerPath = (path == null || path.trim().isEmpty)
        ? null
        : path.trim();
    await _libraryBackupPreferencesService.setWebDavServerPath(
      _webDavServerPath,
    );
    notifyListeners();
  }

  Future<void> setWebDavAutoExportEnabled(bool value) async {
    _webDavAutoExportEnabled = value;
    await _libraryBackupPreferencesService.setAutoExportEnabled(value);
    if (value) {
      _startPeriodicExportTimerIfNeeded();
    } else {
      _cancelPeriodicExportTimer();
      _cancelSyncRetry();
    }
    notifyListeners();
  }

  Future<void> setWebDavAutoImportEnabled(bool value) async {
    _webDavAutoImportEnabled = value;
    await _libraryBackupPreferencesService.setAutoImportEnabled(value);
    await _updatePendingAutoImportAvailability();
    notifyListeners();
  }

  Future<void> setWebDavMaxVersions(int value) async {
    _webDavMaxVersions = value;
    await _libraryBackupPreferencesService.setMaxVersions(value);
    notifyListeners();
  }

  /// The label embedded in backups this device uploads, shown to other
  /// devices in the restore picker and the pending-import prompt. Falls back
  /// to a generic platform-based label until the user sets one explicitly.
  Future<String> deviceName() => _deviceIdentityService.deviceName();

  /// The user-chosen device label, or `null` if the user hasn't set one (in
  /// which case [deviceName] falls back to a generic platform-based label).
  Future<String?> storedDeviceName() =>
      _deviceIdentityService.storedDeviceName();

  Future<void> setDeviceName(String? name) =>
      _deviceIdentityService.setDeviceName(name);

  Future<void> refreshWebDavSyncStatus() async {
    _webDavSyncStatus = WebDavSyncStatus.checking;
    notifyListeners();
    await _loadBackupPreferences();
    await _updatePendingAutoImportAvailability();
    notifyListeners();
  }

  /// Dismisses the pending import prompt for the current remote backup version.
  ///
  /// The prompt will reappear if the remote backup is replaced by a newer one.
  Future<void> dismissPendingImport() async {
    final remoteModifiedAt = _pendingImportRemoteModifiedAt;
    if (remoteModifiedAt == null) return;
    await _libraryBackupPreferencesService.setPendingImportDismissedAt(
      remoteModifiedAt,
    );
    final remoteRevision = _pendingImportRemoteRevision;
    if (remoteRevision != null) {
      await _libraryBackupPreferencesService.setPendingImportDismissedRevision(
        remoteRevision,
      );
    }
    _pendingWebDavImport = false;
    _pendingImportRemoteModifiedAt = null;
    _pendingImportRemoteRevision = null;
    notifyListeners();
  }

  /// Immediately checkpoints the database and uploads a backup to WebDAV.
  ///
  /// Only available when the session is [AppSessionStatus.ready] and WebDAV
  /// auto-export is configured. Returns a translation key on error or `null`
  /// on success.
  ///
  /// Merges first if another device has moved the backup on. The library is
  /// replaced under the open screens then, so they are torn down for it.
  Future<String?> exportNow({
    Map<String, MergeSide> mergeChoices = const {},
  }) async {
    if (_isBusy || _isExporting) return 'database_busy';
    if (_database == null || _currentPassphrase == null) return 'database_busy';
    if (!_webDavAutoExportEnabled || !isWebDavConfigured) {
      return 'webdav_not_configured';
    }

    _isExporting = true;
    // The user asked for this one and is waiting for the answer, so hold the
    // app still until it is done.
    _isBlockingExport = true;
    notifyListeners();
    var hidScreens = false;
    try {
      final client = await createWebDavClient();
      if (client != null && await _isMergeableRemoteAhead(client)) {
        _cancelInactivityTimer();
        hidScreens = true;
        _status = AppSessionStatus.loading;
        notifyListeners();
        await Future<void>.delayed(const Duration(milliseconds: 16));
      }
      await _flushAndAutoExport(
        mayMerge: hidScreens,
        force: true,
        mergeChoices: mergeChoices,
      );
      return null;
    } finally {
      if (hidScreens && _status == AppSessionStatus.loading) {
        _status = AppSessionStatus.ready;
        _resetInactivityTimer();
        _startPeriodicExportTimerIfNeeded();
      }
      _isExporting = false;
      _isBlockingExport = false;
      notifyListeners();
    }
  }

  /// Merges again with a decision for every entry in [mergeConflicts].
  ///
  /// The server may have moved on since they were listed; then there can be
  /// new ones, and nothing is written yet. Returns a translation key unless
  /// everything is settled.
  Future<String?> resolveMergeConflicts(Map<String, MergeSide> choices) async {
    final errorCode = await exportNow(mergeChoices: choices);
    if (errorCode != null) return errorCode;
    if (_mergeConflicts.isNotEmpty) return 'merge_conflicts_changed';
    return _lastBackupMessageIsError ? _lastBackupMessageCode : null;
  }

  /// Resolves a sync conflict by keeping this device's current local content
  /// and overwriting the canonical backup with it.
  ///
  /// [canonicalRevision] is the revision token currently on the server (from
  /// the canonical [WebDavBackupEntry] the conflict was detected against).
  /// Adopting it as this device's "last known revision" tells the next
  /// export it has now acknowledged that remote state and intends to
  /// supersede it, so the export proceeds instead of raising another
  /// conflict. The conflict copy itself is left on the server untouched —
  /// nothing is deleted by resolving this way.
  ///
  /// Adopting the remote revision is only safe for the duration of the
  /// export it enables: if that upload does not land, the adopted revision
  /// must not survive, or the *next* auto-export would silently overwrite
  /// the server copy without ever surfacing the conflict again. So it is
  /// rolled back unless the export actually succeeds.
  ///
  /// Returns a translation key on error or `null` on success.
  Future<String?> keepThisDeviceVersionAfterConflict({
    required String? canonicalRevision,
  }) async {
    if (_isBusy || _isExporting) return 'database_busy';
    if (_database == null || _currentPassphrase == null) {
      return 'database_busy';
    }
    if (!isWebDavConfigured) return 'webdav_not_configured';

    final previousRevision = _lastKnownRevision;
    final previousExportedAt = _lastExportedAt;

    _lastKnownRevision = canonicalRevision;
    await _libraryBackupPreferencesService.setLastKnownRevision(
      canonicalRevision,
    );

    final errorCode = await exportNow();

    // exportNow reports upload failures through the backup status message
    // rather than its return value, so a null return is not proof the
    // export landed. _lastExportedAt only advances on a completed upload,
    // which makes it the authoritative signal here.
    final exported =
        _lastExportedAt != null && _lastExportedAt != previousExportedAt;
    if (errorCode != null || !exported) {
      _lastKnownRevision = previousRevision;
      await _libraryBackupPreferencesService.setLastKnownRevision(
        previousRevision,
      );
      return errorCode ?? _lastBackupMessageCode ?? 'backup_export_failed';
    }

    return null;
  }

  /// Returns `true` if the WebDAV connection test succeeded.
  Future<bool> testWebDavConnection({
    String? url,
    String? username,
    String? password,
  }) async {
    final effectiveUrl = url ?? _webDavUrl;
    if (effectiveUrl == null || effectiveUrl.isEmpty) return false;
    final effectiveUsername = username ?? _webDavUsername ?? '';
    final dbFile = await _databasePathService.getDatabaseFile();
    final effectivePassword =
        password ?? await _keyService.getWebDavPassword(dbFile) ?? '';
    final client = webdav.newClient(
      effectiveUrl,
      user: effectiveUsername,
      password: effectivePassword,
    );
    try {
      await client.ping();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> restorePendingAutoImport() async {
    if (_isBusy) return 'database_busy';
    if (!_pendingWebDavImport) return 'no_newer_backup_available';
    final destinationPath = await _databasePathService.getCurrentDatabasePath();
    final remotePath = LibraryBackupService.remoteBackupPath(
      _webDavServerPath ?? '/',
      destinationPath,
    );
    return _restoreWebDavBackupInternal(
      destinationPath: destinationPath,
      remotePath: remotePath,
      persistDestinationPath: false,
      operation: 'restore pending WebDAV auto import',
    );
  }

  Future<List<WebDavBackupEntry>> listWebDavBackups() async {
    await _loadBackupPreferences();
    final client = await createWebDavClient();
    if (client == null) return const [];
    return _libraryBackupService.listRemoteBackups(
      client: client,
      serverPath: _webDavServerPath ?? '/',
    );
  }

  /// The unresolved conflict for the library currently open, or `null` if
  /// there is none (or the server cannot be reached).
  ///
  /// Fetches the full backup listing, so call it when opening the resolution
  /// screen rather than on every sync check — [hasPendingSyncConflict] is the
  /// cheap signal.
  Future<({WebDavBackupEntry canonical, WebDavBackupEntry conflict})?>
  pendingConflict() async {
    if (!isWebDavConfigured) return null;
    final currentDatabasePath = await _databasePathService
        .getCurrentDatabasePath();
    final libraryName = LibraryBackupService.libraryNameForBackupFile(
      LibraryBackupService.backupFileNameForDatabasePath(currentDatabasePath),
    );
    final backups = await listWebDavBackups();
    final pairs = LibraryBackupService.pendingConflictPairs(
      backups,
      libraryName: libraryName,
    );
    if (pairs.isEmpty) {
      // The listing came back and holds nothing to reconcile — another
      // device cleaned up, or the pair is no longer complete. Either way
      // this device must stop reporting a conflict it cannot act on;
      // leaving the flag set is what strands the indicator after the UI
      // reports the conflict as resolved.
      if (_hasPendingSyncConflict ||
          _webDavSyncStatus == WebDavSyncStatus.conflict) {
        _clearPendingConflictState();
        if (_webDavSyncStatus == WebDavSyncStatus.conflict) {
          _webDavSyncStatus = WebDavSyncStatus.current;
        }
        notifyListeners();
      }
      return null;
    }
    return pairs.first;
  }

  /// Downloads both sides of a sync conflict and returns a summary of what
  /// differs between them. Shown on the conflict resolution screen so the
  /// teacher can make an informed choice.
  ///
  /// Returns `null` if either backup cannot be downloaded or read — the
  /// screen still offers both sides, it just cannot say what is in them.
  Future<ConflictDiffSummary?> conflictDiff({
    required String conflictRemotePath,
    required String canonicalRemotePath,
  }) async {
    final client = await createWebDavClient();
    if (client == null) return null;

    // Both archives are SQLCipher-encrypted; the diff cannot read a single
    // row without the passphrase to derive each snapshot's key from.
    final passphrase = _currentPassphrase;
    if (passphrase == null) return null;

    try {
      final conflictBytes = await _libraryBackupService
          .downloadBackupFromWebDav(
            client: client,
            remotePath: conflictRemotePath,
          );
      final canonicalBytes = await _libraryBackupService
          .downloadBackupFromWebDav(
            client: client,
            remotePath: canonicalRemotePath,
          );
      // Unpacking the archives, opening two SQLCipher databases and
      // scanning every row is synchronous work that would otherwise stall
      // the frame pump for a few hundred milliseconds at a stretch. None of
      // it touches a platform channel or the open database, so it runs off
      // the UI isolate. Nothing from `this` may be captured here — the
      // closure is copied into the new isolate, and the controller is not
      // sendable. KeyService holds no instance state, so the isolate builds
      // its own.
      return await Isolate.run(
        () => ConflictDiffService().compare(
          thisDeviceBytes: conflictBytes,
          serverBytes: canonicalBytes,
          passphrase: passphrase,
        ),
      );
    } catch (error, stackTrace) {
      _logUnexpectedError(
        operation: 'compute conflict diff',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Marks a conflict copy as reconciled once the user has picked a side.
  ///
  /// The copy is archived rather than deleted — it may hold the only record
  /// of the side that lost — but it stops counting as an open conflict, so
  /// every device stops reporting one.
  Future<void> markConflictResolved({required String conflictFileName}) async {
    final client = await createWebDavClient();
    if (client != null) {
      await _libraryBackupService.archiveResolvedConflictCopy(
        client: client,
        serverPath: _webDavServerPath ?? '/',
        conflictFileName: conflictFileName,
      );
    }
    _clearPendingConflictState();
    if (_webDavSyncStatus == WebDavSyncStatus.conflict) {
      _webDavSyncStatus = WebDavSyncStatus.current;
    }
    notifyListeners();
  }

  /// Resolves a sync conflict by taking the server's version: restores the
  /// canonical backup over this device's library, then archives the conflict
  /// copy so every device stops reporting the conflict.
  ///
  /// Both halves have to run here rather than in the caller. Restoring the
  /// library that is currently open closes the database and locks the
  /// session, which sends the router to the unlock screen and tears down
  /// whatever pushed the resolution screen — so a follow-up
  /// [markConflictResolved] issued from the UI never arrives, the
  /// `_CONFLICT_` copy stays on the server, and the next sync check reports
  /// the same conflict again on every device.
  ///
  /// Returns a translation key on error or `null` on success.
  Future<String?> useServerVersionAfterConflict({
    required String canonicalRemotePath,
    required String conflictFileName,
  }) async {
    final destinationPath = await _databasePathService.getCurrentDatabasePath();
    final errorCode = await restoreWebDavBackup(
      remotePath: canonicalRemotePath,
      destinationPath: destinationPath,
      createNew: false,
    );
    if (errorCode != null) return errorCode;

    // This device took the server's side. The copy still holds the local
    // changes that lost, so it is archived rather than deleted — but it is
    // no longer an open conflict.
    await markConflictResolved(conflictFileName: conflictFileName);
    return null;
  }

  Future<String?> restoreWebDavBackup({
    required String remotePath,
    required String destinationPath,
    bool createNew = true,
  }) async {
    if (_isBusy) return 'database_busy';

    if (createNew &&
        await _databasePathService.databasePathExists(destinationPath)) {
      return 'database_already_exists';
    }

    return _restoreWebDavBackupInternal(
      destinationPath: destinationPath,
      remotePath: remotePath,
      persistDestinationPath: true,
      operation: 'restore WebDAV backup',
    );
  }

  Future<bool> recoverAccess({
    required String recoveryKey,
    required String newPassphrase,
  }) async {
    if (_isBusy) {
      return false;
    }

    _isBusy = true;
    _beginLoading();

    try {
      final dbFile = await _databasePathService.getDatabaseFile();
      final validRecoveryKey = await _keyService.verifyRecoveryKey(
        dbFile: dbFile,
        recoveryKey: recoveryKey,
      );
      if (!validRecoveryKey) {
        _setLockedError(AppSessionErrorCode.invalidRecoveryKey);
        return false;
      }

      final allowRepair = await _securityPreferencesService.wasSessionDirty();
      final integrityValid = await _keyService.validateIntegrity(
        dbFile: dbFile,
        recoveryKey: recoveryKey,
        allowRepair: allowRepair,
      );
      if (!integrityValid) {
        _setLockedError(AppSessionErrorCode.integrityCheckFailed);
        return false;
      }

      final recoveredDatabaseKey = await _keyService.recoverPassphrase(
        dbFile: dbFile,
        recoveryKey: recoveryKey,
        newPassphrase: newPassphrase,
      );
      if (recoveredDatabaseKey == null) {
        _setLockedError(AppSessionErrorCode.recoveryNotAvailable);
        return false;
      }

      await _openDatabase(newPassphrase);
      await _keyService.writeIntegrityManifest(
        dbFile: dbFile,
        passphrase: newPassphrase,
      );
      await _securityPreferencesService.setSessionDirty(true);
      _pendingRecoveryKey = null;
      _status = AppSessionStatus.ready;
      _resetInactivityTimer();
      _startPeriodicExportTimerIfNeeded();
      return true;
    } catch (error, stackTrace) {
      await _handleFatalError(
        operation: 'recover access',
        error: error,
        stackTrace: stackTrace,
        errorCode: AppSessionErrorCode.errorLoadingDatabase,
      );
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> _openDatabase(String passphrase) async {
    await _closeDatabase();
    final file = await _databasePathService.getDatabaseFile();
    final databaseKey = await _keyService.deriveDatabaseKey(
      dbFile: file,
      passphrase: passphrase,
    );

    await _copyLibraryAsideIfMigrationPending(file: file, key: databaseKey);

    final database = AppDatabase.open(dbFile: file, databaseKey: databaseKey);
    await database.customSelect('SELECT 1').getSingle();
    await database.checkpointAndTruncate();
    _integrityWarning = !await _passesQuickCheck(database);

    if (database.wasCreated) {
      try {
        await seedNewLibrary(database);
      } on Object catch (error, stackTrace) {
        // A library that opens without default timeframes is usable; one that
        // refuses to open because seeding failed is not.
        developer.log(
          'Could not seed the new library',
          name: 'classi.session',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }

    _openedAt = await database.lastModified();
    _database = database;
    _currentPassphrase = passphrase;
    _currentDatabaseKey = databaseKey;
  }

  /// Takes an untouched copy of the library when opening it would run a schema
  /// migration.
  ///
  /// Migrations rewrite tables in place and there is no undo; without this the
  /// only copy of a teacher's data is the one being migrated. Any failure here
  /// is logged and ignored — refusing to open a library because the safety net
  /// could not be set up would be worse than opening it without one.
  Future<void> _copyLibraryAsideIfMigrationPending({
    required File file,
    required String key,
  }) async {
    try {
      final onDiskVersion = await readOnDiskSchemaVersion(
        dbFile: file,
        databaseKey: key,
      );
      // 0 means a brand-new file, null means "could not tell".
      if (onDiskVersion == null ||
          onDiskVersion == 0 ||
          onDiskVersion >= AppDatabase.currentSchemaVersion) {
        return;
      }

      final copy = await _databasePathService.createSafetyCopy(
        reason: 'pre-v${AppDatabase.currentSchemaVersion}',
      );
      developer.log(
        'Copied library aside before migrating from schema version '
        '$onDiskVersion: $copy',
        name: 'classi.session',
      );
    } on Object catch (error, stackTrace) {
      developer.log(
        'Could not copy the library aside before migrating',
        name: 'classi.session',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Runs `PRAGMA quick_check` and reports whether the database looks intact.
  ///
  /// Deliberately non-blocking: a damaged page should warn the teacher so they
  /// can restore a backup, not lock them out of data that is still mostly
  /// readable.
  Future<bool> _passesQuickCheck(AppDatabase database) async {
    try {
      final rows = await database.customSelect('PRAGMA quick_check;').get();
      if (rows.isEmpty) return true;
      final first = rows.first.data.values.first;
      return first is String && first.toLowerCase() == 'ok';
    } on Object catch (error, stackTrace) {
      developer.log(
        'Integrity quick_check failed to run',
        name: 'classi.session',
        error: error,
        stackTrace: stackTrace,
      );
      return true;
    }
  }

  Future<void> _closeDatabase() async {
    final database = _detachDatabase();
    if (database != null) {
      await database.close();
    }
  }

  AppDatabase? _detachDatabase() {
    _cancelInactivityTimer();
    _cancelBackgroundLockGrace();
    _cancelPeriodicExportTimer();
    _cancelSyncRetry();
    final database = _database;
    _database = null;
    _currentPassphrase = null;
    _currentDatabaseKey = null;
    _integrityWarning = false;
    return database;
  }

  @protected
  Future<void> closeDatabaseAfterLockTransition(AppDatabase? database) async {
    // Let the locked route replace the database-backed UI before closing the
    // database so active stream listeners can dispose cleanly. Use a short
    // event-loop delay instead of SchedulerBinding.endOfFrame so this also
    // completes in controller tests without a pumped frame.
    await Future<void>.delayed(const Duration(milliseconds: 16));
    if (database != null) {
      await database.close();
    }
  }

  Future<void> _waitForPendingLockCleanup() async {
    final pendingLockCleanup = _pendingLockCleanup;
    if (pendingLockCleanup != null) {
      await pendingLockCleanup;
    }
  }

  Future<void> _runPendingLockCleanup(AppDatabase? database) async {
    try {
      await closeDatabaseAfterLockTransition(database);
    } catch (error, stackTrace) {
      _logUnexpectedError(
        operation: 'close database on lock',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _pendingLockCleanup = null;
      notifyListeners();
    }
  }

  Future<void> _loadSecurityPreferences() async {
    _lockOnBackground = await _securityPreferencesService.lockOnBackground();
    _inactivityTimeout = await _securityPreferencesService.inactivityTimeout();
    _backgroundLockGrace = await _securityPreferencesService
        .backgroundLockGrace();
    _biometricEnabled = await _securityPreferencesService.biometricEnabled();
  }

  Future<void> _loadBackupPreferences() async {
    _webDavAutoExportEnabled = await _libraryBackupPreferencesService
        .autoExportEnabled();
    _webDavAutoImportEnabled = await _libraryBackupPreferencesService
        .autoImportEnabled();
    _webDavUrl = await _libraryBackupPreferencesService.webDavUrl();
    _webDavUsername = await _libraryBackupPreferencesService.webDavUsername();
    _webDavServerPath = await _libraryBackupPreferencesService
        .webDavServerPath();
    _webDavMaxVersions = await _libraryBackupPreferencesService.maxVersions();
    _lastExportedAt = await _libraryBackupPreferencesService.lastExportedAt();
    _lastImportedAt = await _libraryBackupPreferencesService.lastImportedAt();
    _lastKnownRevision = await _libraryBackupPreferencesService
        .lastKnownRevision();
  }

  Future<void> _resolveCurrentDatabaseState() async {
    await _refreshDatabasePath();
    final dbFile = await _databasePathService.getDatabaseFile();
    final hasSecuritySetup = await _keyService.hasSecuritySetup(dbFile);
    if (!hasSecuritySetup) {
      await _closeDatabase();
      _pendingRecoveryKey = null;
      _status = AppSessionStatus.needsSetup;
      await _updatePendingAutoImportAvailability();
      return;
    }

    await _closeDatabase();
    _pendingRecoveryKey = null;
    _status = AppSessionStatus.locked;
    await _updatePendingAutoImportAvailability();
  }

  Future<void> _refreshDatabasePath() async {
    _databasePath = await _databasePathService.getCurrentDatabasePath();
  }

  Future<void> _persistOpenDatabaseState({
    required bool markSessionClean,
    bool closeDatabaseAfterSnapshot = true,
    bool runAutoExport = true,
  }) async {
    if (_database == null || _currentPassphrase == null) {
      developer.log(
        'persistOpenDatabaseState: skipped (no open database)',
        name: 'classi.backup',
      );
      return;
    }

    await _prepareDatabaseSnapshot(
      closeDatabaseAfterSnapshot: closeDatabaseAfterSnapshot,
    );
    if (runAutoExport) {
      // Merging needs the library open, and nobody working in it.
      await _runAutoExportIfConfigured(mayMerge: !closeDatabaseAfterSnapshot);
    }
    await _securityPreferencesService.setSessionDirty(!markSessionClean);
    await _updatePendingAutoImportAvailability();
  }

  Future<void> _prepareDatabaseSnapshot({
    required bool closeDatabaseAfterSnapshot,
  }) async {
    final database = _database;
    final passphrase = _currentPassphrase;
    if (database == null || passphrase == null) {
      throw StateError('Database is not ready.');
    }

    final dbFile = await _databasePathService.getDatabaseFile();
    await database.checkpointAndTruncate();
    await _rememberLibraryTimestamp();
    if (closeDatabaseAfterSnapshot) {
      await _closeDatabase();
    }
    await _keyService.writeIntegrityManifest(
      dbFile: dbFile,
      passphrase: passphrase,
    );
  }

  /// Checkpoints the WAL and runs auto-export without locking the app.
  ///
  /// Used when the app is backgrounded with lock-on-background disabled.
  /// The database remains open so the user can resume seamlessly.
  Future<void> _flushAndAutoExport({
    bool mayMerge = false,
    bool force = false,
    Map<String, MergeSide> mergeChoices = const {},
  }) async {
    final database = _database;
    if (database == null || _currentPassphrase == null) return;

    try {
      await database.checkpointAndTruncate();
      await _rememberLibraryTimestamp();
    } catch (error, stackTrace) {
      _logUnexpectedError(
        operation: 'checkpoint before background auto export',
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }
    if (_disposed) return;

    _isExporting = true;
    notifyListeners();
    try {
      await _runAutoExportIfConfigured(
        mayMerge: mayMerge,
        force: force,
        mergeChoices: mergeChoices,
      );
      await _updatePendingAutoImportAvailability();
    } finally {
      _isExporting = false;
      if (!_disposed) notifyListeners();
    }
  }

  /// Uploads the library unless the server already has everything in it.
  ///
  /// When another device has moved the backup on, its changes are merged
  /// first. That only happens with [mayMerge]: the merge can renumber what an
  /// open screen is showing. Otherwise the upload waits for a better moment.
  Future<void> _runAutoExportIfConfigured({
    bool mayMerge = false,
    bool force = false,
    Map<String, MergeSide> mergeChoices = const {},
  }) async {
    developer.log(
      'auto export check: enabled=$_webDavAutoExportEnabled '
      'configured=$isWebDavConfigured url=$_webDavUrl',
      name: 'classi.backup',
    );
    if (!_webDavAutoExportEnabled || !isWebDavConfigured) return;

    final client = await createWebDavClient();
    if (client == null) return;

    developer.log(
      'starting WebDAV export to $_webDavUrl '
      'serverPath=${_webDavServerPath ?? "/"}',
      name: 'classi.backup',
    );
    try {
      if (await _isMergeableRemoteAhead(client)) {
        if (!mayMerge) return;
        // Without automatic import, only what has to be uploaded is a reason
        // to take in the other device's changes.
        if (!_webDavAutoImportEnabled && !force && !await _hasLocalChanges()) {
          return;
        }
        final merged = await _mergeRemoteChanges(client, mergeChoices);
        if (merged != null && !merged.applied) {
          _setBackupMessage('merge_conflicts_pending', isError: true);
          _cancelSyncRetry();
          return;
        }
      }
      if (!force && !await _hasLocalChanges()) {
        // A new revision without new content would only make every other
        // device fetch it.
        _setBackupMessage('backup_exported');
        _cancelSyncRetry();
        return;
      }

      final currentDatabasePath = await _databasePathService
          .getCurrentDatabasePath();
      final exportedAt = await _libraryBackupService.exportBackupToWebDav(
        client: client,
        sourceDatabasePath: currentDatabasePath,
        serverPath: _webDavServerPath ?? '/',
        maxVersions: _webDavMaxVersions,
        deviceId: await _deviceIdentityService.getOrCreateDeviceId(),
        deviceName: await _deviceIdentityService.deviceName(),
        parentRevision: _lastKnownRevision,
      );
      _lastExportedAt = exportedAt;
      await _libraryBackupPreferencesService.setLastExportedAt(exportedAt);
      final backupFileName = LibraryBackupService.backupFileNameForDatabasePath(
        currentDatabasePath,
      );
      final remoteModifiedAt = await _libraryBackupService
          .getRemoteBackupModifiedAt(
            client: client,
            serverPath: _webDavServerPath ?? '/',
            backupFileName: backupFileName,
          );
      // Treat the freshly uploaded canonical backup as already acknowledged on
      // this device. Otherwise the server mTime can make our own export look
      // like a newer backup on the next launch.
      await _libraryBackupPreferencesService.setPendingImportDismissedAt(
        remoteModifiedAt ?? exportedAt,
      );

      // Record what we just uploaded as the revision this device knows
      // about, so the next export can tell whether another device has
      // pushed a change in the meantime.
      final uploadedInfo = await _libraryBackupService
          .getRemoteBackupDeviceInfo(
            client: client,
            remotePath: LibraryBackupService.remoteBackupPath(
              _webDavServerPath ?? '/',
              currentDatabasePath,
            ),
          );
      if (uploadedInfo.revision != null) {
        _lastKnownRevision = uploadedInfo.revision;
        await _libraryBackupPreferencesService.setLastKnownRevision(
          _lastKnownRevision,
        );
        // Suppress the pending-import prompt for the backup we just uploaded.
        // The revision check would catch this anyway (remoteRevision will match
        // lastKnownRevision), but the mTime-based fallback for pre-revision
        // backups also needs the dismiss record.
        await _libraryBackupPreferencesService
            .setPendingImportDismissedRevision(uploadedInfo.revision);
      }

      developer.log('WebDAV export succeeded', name: 'classi.backup');
      _mergeConflicts = const [];
      _setBackupMessage('backup_exported');
      _cancelSyncRetry();
    } on WebDavSyncConflictException catch (error) {
      developer.log(
        'WebDAV export conflict: ${error.message}',
        name: 'classi.backup',
      );
      // Do NOT adopt the remote revision here: this device has not seen the
      // other side's changes, so the next export must conflict again rather
      // than silently overwrite them. What must not repeat is the *upload* —
      // the conflict copy is keyed on this device, so each attempt refreshes
      // the one file instead of leaving another behind.
      _hasPendingSyncConflict = true;
      _pendingConflictDeviceName = error.conflictingDeviceName;
      _webDavSyncStatus = WebDavSyncStatus.conflict;
      _setBackupMessage('backup_export_conflict', isError: true);
      // A conflict is not transient — it needs the user to pick a side.
      _cancelSyncRetry();
    } on WebDavSyncBusyException catch (error) {
      developer.log(
        'WebDAV export skipped: ${error.message}',
        name: 'classi.backup',
      );
      _setBackupMessage('backup_export_busy', isError: true);
      _scheduleSyncRetry();
    } catch (error, stackTrace) {
      _logUnexpectedError(
        operation: 'run auto WebDAV export',
        error: error,
        stackTrace: stackTrace,
      );
      _setBackupMessage('backup_export_failed', isError: true);
      _scheduleSyncRetry();
    }
  }

  Future<bool> _canMerge() async =>
      _lastKnownRevision != null &&
      await _librarySyncService.hasBase(
        await _databasePathService.getCurrentDatabasePath(),
        _lastKnownRevision,
      );

  /// Whether another device moved the backup on to a version this device can
  /// merge. `false` as well when the server does not answer.
  Future<bool> _isMergeableRemoteAhead(webdav.Client client) async {
    if (!await _canMerge()) return false;
    final info = await _libraryBackupService.getRemoteBackupDeviceInfo(
      client: client,
      remotePath: LibraryBackupService.remoteBackupPath(
        _webDavServerPath ?? '/',
        await _databasePathService.getCurrentDatabasePath(),
      ),
    );
    return info.revision != null &&
        info.revision != _lastKnownRevision &&
        info.revision != _unmergeableRevision;
  }

  /// Errs on the side of uploading: a needless backup is a nuisance, a
  /// missing one is a loss.
  Future<bool> _hasLocalChanges() async {
    final passphrase = _currentPassphrase;
    final databaseKey = _currentDatabaseKey;
    if (passphrase == null || databaseKey == null) return true;
    try {
      return await _librarySyncService.hasLocalChanges(
        libraryPath: await _databasePathService.getCurrentDatabasePath(),
        revision: _lastKnownRevision,
        passphrase: passphrase,
        databaseKey: databaseKey,
      );
    } on Object catch (error, stackTrace) {
      developer.log(
        'Could not compare the library with the synced version',
        name: 'classi.backup',
        error: error,
        stackTrace: stackTrace,
      );
      return true;
    }
  }

  /// Merges the server's version into the open library.
  ///
  /// Returns `null` when that version cannot be merged; the choice between
  /// two whole versions is left then. Throws when it cannot be downloaded.
  Future<MergeResult?> _mergeRemoteChanges(
    webdav.Client client,
    Map<String, MergeSide> choices,
  ) async {
    final database = _database;
    final passphrase = _currentPassphrase;
    final databaseKey = _currentDatabaseKey;
    if (database == null || passphrase == null || databaseKey == null) {
      return null;
    }
    final libraryPath = await _databasePathService.getCurrentDatabasePath();
    final bytes = await _libraryBackupService.downloadBackupFromWebDav(
      client: client,
      remotePath: LibraryBackupService.remoteBackupPath(
        _webDavServerPath ?? '/',
        libraryPath,
      ),
    );

    String? revision;
    try {
      // From the archive rather than its sidecar: another upload may have
      // come in between reading the two.
      revision = LibraryBackupService.revisionOf(bytes);
      if (revision == null) return null;
      await database.checkpointAndTruncate();
      await _databasePathService.createSyncSafetyCopy();
      final result = await _librarySyncService.merge(
        libraryPath: libraryPath,
        revision: _lastKnownRevision,
        remoteBytes: bytes,
        passphrase: passphrase,
        databaseKey: databaseKey,
        choices: choices,
      );
      _mergeConflicts = result.conflicts;
      if (!result.applied) return result;

      await _libraryBackupService.rememberSyncBase(
        databasePath: libraryPath,
        archiveBytes: bytes,
        revision: revision,
      );
      _lastKnownRevision = revision;
      await _libraryBackupPreferencesService.setLastKnownRevision(revision);
      final now = DateTime.now().toUtc();
      _lastImportedAt = now;
      await _libraryBackupPreferencesService.setLastImportedAt(now);
      await _followMovedIds(libraryPath, result.movedIds);
      _librarySettingsVersion++;

      await database.checkpointAndTruncate();
      await _rememberLibraryTimestamp();
      await _keyService.writeIntegrityManifest(
        dbFile: await _databasePathService.getDatabaseFile(),
        passphrase: passphrase,
      );
      database.refreshAllStreams();
      return result;
    } on Object catch (error, stackTrace) {
      _logUnexpectedError(
        operation: 'merge the version on the server',
        error: error,
        stackTrace: stackTrace,
      );
      _unmergeableRevision = revision;
      return null;
    }
  }

  Future<void> _followMovedIds(
    String libraryPath,
    Map<String, Map<int, int>> movedIds,
  ) async {
    const shownInRoutes = {
      'school_years_table',
      'groups_table',
      'students_table',
      'exams_table',
      'lists_table',
    };
    if (movedIds.keys.any(shownInRoutes.contains)) _routeMayBeStale = true;
    await TypstSettingsStore().moveIds(
      libraryPath,
      movedIds['exams_table'] ?? const {},
    );
    await MaterialSettingsStore().moveIds(
      libraryPath,
      movedIds['groups_table'] ?? const {},
    );
  }

  /// Takes in what other devices changed before the first screen opens.
  /// Returns whether there is something to upload in return.
  ///
  /// Never keeps the library from opening, and not for long either: with no
  /// answer from the server within a few seconds, the merge waits for the
  /// next lock or unlock.
  Future<bool> _mergeOnUnlock() async {
    if (!_webDavAutoImportEnabled || !isWebDavConfigured) return false;
    try {
      if (!await _canMerge()) return false;
      final client = await createWebDavClient();
      if (client == null) return false;
      final ahead = await _isMergeableRemoteAhead(client)
          .timeout(const Duration(seconds: 4), onTimeout: () => false);
      if (!ahead) return false;
      client
        ..setConnectTimeout(4000)
        ..setReceiveTimeout(20000);
      final result = await _mergeRemoteChanges(client, const {});
      await _updatePendingAutoImportAvailability();
      return result != null && result.applied && result.differsFromServer;
    } on Object catch (error, stackTrace) {
      _logUnexpectedError(
        operation: 'fetch changes from other devices',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  /// Schedules a retry of the auto-export after a transient failure (busy
  /// lock or network error). Conflicts are not retried — they need manual
  /// resolution. The backoff grows exponentially: 5s, 15s, 60s, then 5m,
  /// after which the periodic timer takes over.
  void _scheduleSyncRetry() {
    if (_disposed) return;
    if (_status != AppSessionStatus.ready) return;
    if (!_webDavAutoExportEnabled || !isWebDavConfigured) return;

    _cancelSyncRetryTimer();
    if (_syncRetryAttempt >= _syncRetryDelays.length) {
      // Exhausted retries — the periodic timer will try again on its next
      // tick. Reset the ladder so that failure gets a fresh set of retries:
      // leaving the counter at its ceiling would switch retries off for the
      // rest of the session, however long ago the bad patch was.
      developer.log(
        'sync retry exhausted after $_syncRetryAttempt attempts',
        name: 'classi.backup',
      );
      _syncRetryAttempt = 0;
      return;
    }
    final delay = _syncRetryDelays[_syncRetryAttempt];
    _syncRetryAttempt++;
    developer.log(
      'scheduling sync retry #$_syncRetryAttempt in ${delay.inSeconds}s',
      name: 'classi.backup',
    );
    _syncRetryTimer = Timer(delay, () {
      _syncRetryTimer = null;
      unawaited(_runSyncRetry());
    });
  }

  Future<void> _runSyncRetry() async {
    if (!_webDavAutoExportEnabled || !isWebDavConfigured) return;
    if (_status != AppSessionStatus.ready || _isExporting || _isBusy) {
      // Something else is mid-flight. Move to the next rung of the ladder
      // rather than dropping the chain — the export that is running may
      // itself fail, and abandoning the retry here would leave nothing to
      // pick it up until the next periodic tick. Advancing rather than
      // repeating keeps this bounded: it still runs out of rungs.
      _scheduleSyncRetry();
      return;
    }
    developer.log(
      'running sync retry #$_syncRetryAttempt',
      name: 'classi.backup',
    );
    await _flushAndAutoExport();
  }

  void _cancelSyncRetry() {
    _syncRetryAttempt = 0;
    _cancelSyncRetryTimer();
  }

  void _cancelSyncRetryTimer() {
    _syncRetryTimer?.cancel();
    _syncRetryTimer = null;
  }

  void _clearPendingImportState() {
    _pendingWebDavImport = false;
    _pendingImportRemoteModifiedAt = null;
    _pendingImportDeviceName = null;
    _pendingImportRemoteRevision = null;
    _pendingImportMergeable = false;
  }

  void _clearPendingConflictState() {
    _hasPendingSyncConflict = false;
    _pendingConflictDeviceName = null;
  }

  Future<void> _updatePendingAutoImportAvailability() async {
    if (!isWebDavConfigured) {
      _webDavSyncStatus = WebDavSyncStatus.notConfigured;
      _clearPendingImportState();
      _clearPendingConflictState();
      return;
    }

    _webDavSyncStatus = WebDavSyncStatus.checking;

    final client = await createWebDavClient();
    if (client == null) {
      _webDavSyncStatus = WebDavSyncStatus.notConfigured;
      _clearPendingImportState();
      _clearPendingConflictState();
      return;
    }

    try {
      final currentDatabasePath = await _databasePathService
          .getCurrentDatabasePath();
      final backupFileName = LibraryBackupService.backupFileNameForDatabasePath(
        currentDatabasePath,
      );

      // A conflict outranks everything else here, and is checked before the
      // auto-import setting is consulted: it is about this device's own
      // uploads, not about whether it pulls other devices' changes
      // automatically, so switching auto-import off must not hide one.
      //
      // It is also the one state that never clears on its own, and the
      // device that did *not* raise it can only learn about it this way:
      // the conflicting changes live in a separate file, so the canonical
      // backup below still looks untouched and would otherwise report
      // "up to date" while newer work sits unmerged next to it.
      final conflictNames = await _libraryBackupService.listConflictCopyNames(
        client: client,
        serverPath: _webDavServerPath ?? '/',
        libraryName: LibraryBackupService.libraryNameForBackupFile(
          backupFileName,
        ),
      );
      // Resolving means picking between the conflict copy and the canonical
      // backup, so both have to be there. A conflict copy whose canonical
      // counterpart has gone is not something this device can reconcile:
      // reporting it would light the indicator permanently while the
      // resolution screen — which needs the pair — refuses to open. The copy
      // still shows up under "Available backups", so nothing is hidden.
      final hasCanonicalBackup =
          conflictNames != null && conflictNames.isNotEmpty
          ? await _libraryBackupService.getRemoteBackupModifiedAt(
                  client: client,
                  serverPath: _webDavServerPath ?? '/',
                  backupFileName: backupFileName,
                ) !=
                null
          : false;

      if (conflictNames != null &&
          conflictNames.isNotEmpty &&
          hasCanonicalBackup) {
        _webDavSyncStatus = WebDavSyncStatus.conflict;
        _hasPendingSyncConflict = true;
        _clearPendingImportState();
        final conflictInfo = await _libraryBackupService
            .getRemoteBackupDeviceInfo(
              client: client,
              remotePath: LibraryBackupService.joinServerPath(
                _webDavServerPath ?? '/',
                conflictNames.last,
              ),
            );
        _pendingConflictDeviceName = conflictInfo.deviceName;
        return;
      }
      // Only a listing that actually came back clears the flag; a failed one
      // leaves whatever this device already knows in place.
      if (conflictNames != null) _clearPendingConflictState();

      if (_mergeConflicts.isNotEmpty) {
        _webDavSyncStatus = WebDavSyncStatus.conflict;
        _hasPendingSyncConflict = true;
        _clearPendingImportState();
        return;
      }

      if (!_webDavAutoImportEnabled) {
        _webDavSyncStatus = WebDavSyncStatus.disabled;
        _clearPendingImportState();
        return;
      }

      final backupModified = await _libraryBackupService
          .getRemoteBackupModifiedAt(
            client: client,
            serverPath: _webDavServerPath ?? '/',
            backupFileName: backupFileName,
          );

      if (backupModified == null) {
        _webDavSyncStatus = WebDavSyncStatus.current;
        _clearPendingImportState();
        return;
      }

      // Read the remote revision and device info in one sidecar fetch.
      final remoteInfo = await _libraryBackupService.getRemoteBackupDeviceInfo(
        client: client,
        remotePath: LibraryBackupService.remoteBackupPath(
          _webDavServerPath ?? '/',
          currentDatabasePath,
        ),
      );
      final remoteRevision = remoteInfo.revision;

      // Prefer revision-based comparison when the remote carries a revision
      // token. This is immune to clock skew between devices and the server,
      // which the mTime comparison below is not. When the remote predates
      // revision tracking (remoteRevision is null), fall back to timestamps.
      if (remoteRevision != null) {
        if (remoteRevision == _lastKnownRevision) {
          _webDavSyncStatus = WebDavSyncStatus.current;
          _clearPendingImportState();
          return;
        }
        if (remoteRevision != _unmergeableRevision && await _canMerge()) {
          _pendingWebDavImport = true;
          _pendingImportMergeable = true;
          _webDavSyncStatus = WebDavSyncStatus.behind;
          _pendingImportRemoteModifiedAt = backupModified;
          _pendingImportDeviceName = remoteInfo.deviceName;
          _pendingImportRemoteRevision = remoteRevision;
          return;
        }
        _pendingImportMergeable = false;
        // The remote has moved on to a revision this device hasn't seen.
        // Check whether the user already dismissed this exact revision.
        final dismissedRevision = await _libraryBackupPreferencesService
            .pendingImportDismissedRevision();
        if (dismissedRevision != null && dismissedRevision == remoteRevision) {
          _webDavSyncStatus = WebDavSyncStatus.current;
          _clearPendingImportState();
          return;
        }
        _pendingWebDavImport = true;
        _webDavSyncStatus = WebDavSyncStatus.behind;
        _pendingImportRemoteModifiedAt = backupModified;
        _pendingImportDeviceName = remoteInfo.deviceName;
        _pendingImportRemoteRevision = remoteRevision;
        return;
      }

      // Fallback: timestamp comparison for backups that predate revision
      // tracking.
      final dismissedAt = await _libraryBackupPreferencesService
          .pendingImportDismissedAt();
      if (dismissedAt != null && !backupModified.isAfter(dismissedAt)) {
        _webDavSyncStatus = WebDavSyncStatus.current;
        _clearPendingImportState();
        return;
      }

      // Prefer comparing against our own last-exported / last-imported
      // timestamp (clock-safe). Use whichever is more recent so that a restore
      // also clears the pending-import flag. Fall back to local file mTime for
      // devices that have never exported or imported.
      final lastExported = _lastExportedAt;
      final lastImported = _lastImportedAt;
      final DateTime? localRef;
      if (lastExported != null && lastImported != null) {
        localRef = lastExported.isAfter(lastImported)
            ? lastExported
            : lastImported;
      } else {
        localRef = lastExported ?? lastImported;
      }
      final bool isNewer;
      if (localRef != null) {
        isNewer = backupModified.isAfter(localRef);
      } else {
        DateTime? latestLocalModified;
        for (final artifactPath in DatabasePathService.artifactPathsFor(
          currentDatabasePath,
        )) {
          final artifactFile = File(artifactPath);
          if (!await artifactFile.exists()) continue;
          final modifiedAt = await artifactFile.lastModified();
          if (latestLocalModified == null ||
              modifiedAt.isAfter(latestLocalModified)) {
            latestLocalModified = modifiedAt;
          }
        }
        isNewer =
            latestLocalModified == null ||
            backupModified.isAfter(latestLocalModified);
      }

      _pendingWebDavImport = isNewer;
      _webDavSyncStatus = isNewer
          ? WebDavSyncStatus.behind
          : WebDavSyncStatus.current;
      _pendingImportRemoteModifiedAt = isNewer ? backupModified : null;
      _pendingImportDeviceName = isNewer ? remoteInfo.deviceName : null;
    } catch (error, stackTrace) {
      _logUnexpectedError(
        operation: 'check WebDAV backup availability',
        error: error,
        stackTrace: stackTrace,
      );
      _webDavSyncStatus = WebDavSyncStatus.offline;
      _clearPendingImportState();
    }
  }

  @protected
  Future<webdav.Client?> createWebDavClient() async {
    final url = _webDavUrl;
    if (url == null || url.isEmpty) return null;
    final username = _webDavUsername ?? '';
    final dbFile = await _databasePathService.getDatabaseFile();
    final password = await _keyService.getWebDavPassword(dbFile) ?? '';
    return webdav.newClient(url, user: username, password: password);
  }

  Future<String?> _restoreWebDavBackupInternal({
    required String destinationPath,
    required String remotePath,
    required bool persistDestinationPath,
    required String operation,
  }) async {
    _isBusy = true;
    _beginLoading();

    try {
      await _loadSecurityPreferences();
      await _loadBackupPreferences();

      // If we're restoring into the same library that's currently open, an
      // auto-export here would upload the (stale) local state to the exact
      // remote path we're about to download from, archiving away the newer
      // backup we're trying to restore before we ever read it. Skip the
      // auto-export in that case; it's about to be discarded anyway.
      final currentDatabasePath = await _databasePathService
          .getCurrentDatabasePath();
      final isRestoringCurrentLibrary = p.equals(
        p.normalize(currentDatabasePath),
        p.normalize(destinationPath),
      );
      await _persistOpenDatabaseState(
        markSessionClean: true,
        runAutoExport: !isRestoringCurrentLibrary,
      );

      final client = await createWebDavClient();
      if (client == null) throw StateError('WebDAV is not configured.');

      final bytes = await _libraryBackupService.downloadBackupFromWebDav(
        client: client,
        remotePath: remotePath,
      );
      if (persistDestinationPath) {
        await _databasePathService.setDatabaseFilePath(destinationPath);
        await _refreshDatabasePath();
      }
      final restoredRevision = await _libraryBackupService
          .restoreBackupFromBytes(
            bytes: bytes,
            destinationDatabasePath: destinationPath,
          );

      final importedAt = DateTime.now().toUtc();
      _lastImportedAt = importedAt;
      await _libraryBackupPreferencesService.setLastImportedAt(importedAt);
      await _libraryBackupPreferencesService.setPendingImportDismissedAt(null);
      await _libraryBackupPreferencesService.setPendingImportDismissedRevision(
        null,
      );
      _mergeConflicts = const [];
      _unmergeableRevision = null;
      // Adopt the imported backup's revision as our own so the next export
      // is recognized as building on top of what we just restored, rather
      // than looking like a conflict with it.
      _lastKnownRevision = restoredRevision;
      await _libraryBackupPreferencesService.setLastKnownRevision(
        restoredRevision,
      );

      await _loadSecurityPreferences();
      await _loadBackupPreferences();
      await _resolveCurrentDatabaseState();
      _setBackupMessage('backup_restored');
      return null;
    } catch (error, stackTrace) {
      await _handleFatalError(
        operation: operation,
        error: error,
        stackTrace: stackTrace,
        errorCode: AppSessionErrorCode.errorLoadingDatabase,
      );
      _setBackupMessage('backup_import_failed', isError: true);
      return 'backup_import_failed';
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void _beginLoading() {
    _status = AppSessionStatus.loading;
    _errorCode = null;
    _errorDetails = null;
    notifyListeners();
  }

  void _setLockedError(AppSessionErrorCode errorCode) {
    _status = AppSessionStatus.locked;
    _errorCode = errorCode;
  }

  Future<void> _handleFatalError({
    required String operation,
    required Object error,
    required StackTrace stackTrace,
    required AppSessionErrorCode errorCode,
  }) async {
    _logUnexpectedError(
      operation: operation,
      error: error,
      stackTrace: stackTrace,
    );
    _errorCode = errorCode;
    await _closeDatabase();
    _status = AppSessionStatus.error;
  }

  void _logUnexpectedError({
    required String operation,
    required Object error,
    required StackTrace stackTrace,
  }) {
    _errorDetails = AppSessionErrorDetails(
      operation: operation,
      error: error,
      stackTrace: stackTrace,
      occurredAt: DateTime.now(),
    );
    developer.log(
      'Failed to $operation.',
      name: 'classi.session',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void clearPendingRecoveryKey() {
    if (_pendingRecoveryKey == null) {
      return;
    }
    _pendingRecoveryKey = null;
    notifyListeners();
  }

  void _resetInactivityTimer() {
    _cancelInactivityTimer();
    if (_status != AppSessionStatus.ready || hasPendingRecoveryKey) {
      return;
    }

    _inactivityTimer = Timer(_inactivityTimeout, () {
      unawaited(lock());
    });
  }

  void _cancelInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
  }

  /// Starts the periodic foreground export timer if it isn't already
  /// running and the session is currently eligible (ready, WebDAV
  /// configured, auto-export enabled). Safe to call speculatively —
  /// idempotent and a no-op when not eligible.
  void _startPeriodicExportTimerIfNeeded() {
    if (_periodicExportTimer != null) return;
    if (_status != AppSessionStatus.ready) return;
    if (!_webDavAutoExportEnabled || !isWebDavConfigured) return;

    _periodicExportTimer = Timer.periodic(_periodicExportInterval, (_) {
      unawaited(_runPeriodicExportTick());
    });
  }

  void _cancelPeriodicExportTimer() {
    _periodicExportTimer?.cancel();
    _periodicExportTimer = null;
  }

  Future<void> _runPeriodicExportTick() async {
    if (_status != AppSessionStatus.ready || _isExporting || _isBusy) return;
    await _flushAndAutoExport();
  }

  void _setBackupMessage(String code, {bool isError = false}) {
    _lastBackupMessageCode = code;
    _lastBackupMessageIsError = isError;
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelInactivityTimer();
    _cancelBackgroundLockGrace();
    _cancelPeriodicExportTimer();
    _cancelSyncRetryTimer();
    unawaited(_closeDatabase());
    super.dispose();
  }
}
