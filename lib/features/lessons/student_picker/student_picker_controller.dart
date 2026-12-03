import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../core/storage/project_settings_store.dart';
import '../lesson_support.dart';

/// How long the wheel remembers which students were already picked.
enum StudentPickerMemoryMode {
  /// No memory — every student is always eligible.
  off,

  /// Remember within a single lesson (per group and date).
  lesson,

  /// Remember across the entire school year (per group).
  schoolYear,
}

class StudentPickerController extends ChangeNotifier {
  StudentPickerController({
    required ProjectSettingsStore projectSettingsStore,
    required int groupId,
    required DateTime lessonDate,
  }) : _projectSettingsStore = projectSettingsStore,
       _groupId = groupId,
       _lessonDateKey = encodeLessonDate(lessonDate);

  final ProjectSettingsStore _projectSettingsStore;
  final int _groupId;
  final String _lessonDateKey;

  StudentPickerMemoryMode _memoryMode = StudentPickerMemoryMode.off;
  Set<int> _pickedStudentIds = const {};
  Set<int> _lessonPickedIds = const {};
  // Students taken off the wheel by hand while the memory is off. Kept only
  // for as long as the picker is open, since that mode stores nothing.
  Set<int> _sessionExcludedIds = const {};
  bool _isLoaded = false;

  // Settings writes are read-modify-write over one shared file, so they run
  // one after another instead of racing each other.
  Future<void> _pendingWrite = Future<void>.value();

  StudentPickerMemoryMode get memoryMode => _memoryMode;
  Set<int> get pickedStudentIds => UnmodifiableSetView(_pickedStudentIds);

  /// The students picked during this lesson, whatever the scope is.
  ///
  /// Tracked next to [pickedStudentIds] so a lesson can be forgotten on its
  /// own without giving up the school year.
  Set<int> get lessonPickedIds => UnmodifiableSetView(_lessonPickedIds);

  bool get isLoaded => _isLoaded;

  Future<void> initialize() async {
    final settings = await _projectSettingsStore.read();
    _memoryMode = _parseMode(
      ProjectSettingsStore.stringAt(settings, _modePath),
    );
    _pickedStudentIds = _readPickedIds(settings, _memoryMode);
    _lessonPickedIds = _readIds(settings, _lessonPath);
    _isLoaded = true;
    notifyListeners();
  }

  /// Switches the memory scope and adopts whatever that scope has stored.
  ///
  /// Switching never discards a scope's history — use [resetMemory] for that —
  /// so turning the memory off for one lesson does not lose the school year.
  Future<void> setMemoryMode(StudentPickerMemoryMode mode) async {
    if (mode == _memoryMode) return;
    _memoryMode = mode;
    notifyListeners();
    await _write((settings) {
      ProjectSettingsStore.setPath(settings, _modePath, _serializeMode(mode));
      _pickedStudentIds = _readPickedIds(settings, mode);
    });
    notifyListeners();
  }

  Future<void> markPicked(int studentId) async {
    if (_memoryMode == StudentPickerMemoryMode.off) return;
    if (_pickedStudentIds.contains(studentId) &&
        _lessonPickedIds.contains(studentId)) {
      return;
    }
    _pickedStudentIds = {..._pickedStudentIds, studentId};
    _lessonPickedIds = {..._lessonPickedIds, studentId};
    notifyListeners();
    await _write(_writePicked);
  }

  /// Whether [studentId] is currently kept off the wheel, either because they
  /// were picked or because they were taken off by hand.
  bool isExcluded(int studentId) => _memoryMode == StudentPickerMemoryMode.off
      ? _sessionExcludedIds.contains(studentId)
      : _pickedStudentIds.contains(studentId);

  /// Takes [studentId] off the wheel by hand, as if they had been picked.
  ///
  /// With a memory scope this is stored like a pick, so it lasts as long as
  /// that scope does. With the memory off it only lasts while the picker is
  /// open.
  Future<void> exclude(int studentId) async {
    if (_memoryMode == StudentPickerMemoryMode.off) {
      if (_sessionExcludedIds.contains(studentId)) return;
      _sessionExcludedIds = {..._sessionExcludedIds, studentId};
      notifyListeners();
      return;
    }
    await markPicked(studentId);
  }

  /// Puts [studentId] back on the wheel, even if they were already picked.
  ///
  /// Forgets them in the current scope and in today's lesson, so a later
  /// [resetLesson] does not have to know about them.
  Future<void> include(int studentId) async {
    if (_memoryMode == StudentPickerMemoryMode.off) {
      if (!_sessionExcludedIds.contains(studentId)) return;
      _sessionExcludedIds = {..._sessionExcludedIds}..remove(studentId);
      notifyListeners();
      return;
    }
    if (!_pickedStudentIds.contains(studentId) &&
        !_lessonPickedIds.contains(studentId)) {
      return;
    }
    _pickedStudentIds = {..._pickedStudentIds}..remove(studentId);
    _lessonPickedIds = {..._lessonPickedIds}..remove(studentId);
    notifyListeners();
    await _write(_writePicked);
  }

  /// Forgets the picks made during this lesson, keeping the rest of the year.
  Future<void> resetLesson() async {
    if (_lessonPickedIds.isEmpty) return;
    _pickedStudentIds = _pickedStudentIds.difference(_lessonPickedIds);
    _lessonPickedIds = const {};
    notifyListeners();
    await _write(_writePicked);
  }

  /// Clears the memory once every student in [rosterIds] has had a turn, so
  /// the next spin starts a fresh round instead of keeping a full set forever.
  Future<void> startRound(Iterable<int> rosterIds) async {
    if (_memoryMode == StudentPickerMemoryMode.off) return;
    final roster = rosterIds.toSet();
    if (roster.isEmpty || !roster.every(_pickedStudentIds.contains)) return;
    await _startNewRound();
  }

  /// Forgets every round stored for this group, in all scopes.
  ///
  /// Clearing only the current scope would leave the school year unreachable
  /// whenever the picker is set to something else.
  Future<void> resetMemory() async {
    _pickedStudentIds = const {};
    _lessonPickedIds = const {};
    _sessionExcludedIds = const {};
    notifyListeners();
    await _write(
      (settings) => ProjectSettingsStore.removePath(settings, _groupMemoryPath),
    );
  }

  /// Drops the picks of the current scope only, leaving the other one alone.
  Future<void> _startNewRound() async {
    if (_pickedStudentIds.isEmpty) return;
    _pickedStudentIds = const {};
    if (_memoryMode == StudentPickerMemoryMode.lesson) {
      // In this scope both sets are the same bucket.
      _lessonPickedIds = const {};
    }
    notifyListeners();
    await _write(_writePicked);
  }

  /// The students still eligible to be picked, given the full student list.
  ///
  /// When memory is off, every student not taken off by hand is eligible.
  /// When all students have been picked, the set wraps around and everyone is
  /// eligible again — call [startRound] before spinning to clear the memory
  /// for the new round.
  List<T> eligibleStudents<T>(List<T> all, int Function(T) idOf) {
    final remaining = [
      for (final item in all)
        if (!isExcluded(idOf(item))) item,
    ];
    return remaining.isEmpty ? all : remaining;
  }

  List<String> get _modePath => [
    'studentPicker',
    'modeByGroup',
    'group_$_groupId',
  ];

  List<String> get _groupMemoryPath => [
    'studentPicker',
    'memory',
    'group_$_groupId',
  ];

  List<String> get _byDatePath => [..._groupMemoryPath, 'byDate'];

  List<String> get _lessonPath => [..._byDatePath, _lessonDateKey];

  List<String> get _schoolYearPath => [..._groupMemoryPath, 'schoolYear'];

  /// Where the picked ids of [mode] live, or `null` when the mode stores none.
  List<String>? _pickedPath(StudentPickerMemoryMode mode) {
    switch (mode) {
      case StudentPickerMemoryMode.off:
        return null;
      case StudentPickerMemoryMode.lesson:
        return _lessonPath;
      case StudentPickerMemoryMode.schoolYear:
        return _schoolYearPath;
    }
  }

  Set<int> _readPickedIds(
    Map<String, dynamic> settings,
    StudentPickerMemoryMode mode,
  ) {
    final path = _pickedPath(mode);
    return path == null ? const {} : _readIds(settings, path);
  }

  Set<int> _readIds(Map<String, dynamic> settings, List<String> path) {
    final list = ProjectSettingsStore.listAt(settings, path);
    if (list == null) return const {};
    return {
      for (final value in list)
        if (value is int) value,
    };
  }

  void _writePicked(Map<String, dynamic> settings) {
    if (_memoryMode == StudentPickerMemoryMode.off) return;
    // Today's picks are stored whatever the scope, and the whole map is
    // replaced so the entries of earlier dates go with it.
    ProjectSettingsStore.setPath(settings, _byDatePath, {
      if (_lessonPickedIds.isNotEmpty)
        _lessonDateKey: _sorted(_lessonPickedIds),
    });
    if (_memoryMode == StudentPickerMemoryMode.schoolYear) {
      ProjectSettingsStore.setPath(
        settings,
        _schoolYearPath,
        _sorted(_pickedStudentIds),
      );
    }
  }

  static List<int> _sorted(Set<int> ids) => ids.toList()..sort();

  /// Applies [mutate] to the settings sidecar behind any write still in
  /// flight, so two updates cannot read the same state and overwrite each
  /// other.
  Future<void> _write(void Function(Map<String, dynamic> settings) mutate) {
    final write = _pendingWrite.then(
      (_) => _projectSettingsStore.update((settings) {
        mutate(settings);
        return settings;
      }),
    );
    // Keep the chain usable even if this write fails; the caller still sees it.
    _pendingWrite = write.catchError((Object _) {});
    return write;
  }

  static String _serializeMode(StudentPickerMemoryMode mode) {
    switch (mode) {
      case StudentPickerMemoryMode.off:
        return 'off';
      case StudentPickerMemoryMode.lesson:
        return 'lesson';
      case StudentPickerMemoryMode.schoolYear:
        return 'schoolYear';
    }
  }

  static StudentPickerMemoryMode _parseMode(String? value) {
    switch (value) {
      case 'lesson':
        return StudentPickerMemoryMode.lesson;
      case 'schoolYear':
        return StudentPickerMemoryMode.schoolYear;
      default:
        return StudentPickerMemoryMode.off;
    }
  }
}
