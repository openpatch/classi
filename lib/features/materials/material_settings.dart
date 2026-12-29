import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Where the teacher's own material lives on this computer, and which unit
/// each group got last. Paths mean nothing on another device, so this is not
/// part of the library.
class MaterialSettingsStore {
  static const _rootKey = 'material.root';
  static const _lastUnitsKey = 'material.last_units';

  Future<String?> root() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_rootKey);
  }

  Future<void> setRoot(String? path) async {
    final prefs = await SharedPreferences.getInstance();
    if (path == null) {
      await prefs.remove(_rootKey);
    } else {
      await prefs.setString(_rootKey, path);
    }
  }

  /// Group ids repeat across libraries, so the library is part of the key.
  Future<String?> lastUnit(String databasePath, int groupId) async =>
      (await _lastUnits())['$databasePath#$groupId'];

  Future<void> setLastUnit(
    String databasePath,
    int groupId,
    String unitPath,
  ) async {
    final units = await _lastUnits();
    units['$databasePath#$groupId'] = unitPath;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastUnitsKey, jsonEncode(units));
  }

  /// Follows groups a sync merge gave another number.
  Future<void> moveIds(String databasePath, Map<int, int> moved) async {
    if (moved.isEmpty) return;
    final entries = await _lastUnits();
    final values = {
      for (final MapEntry(key: from, value: to) in moved.entries)
        '$databasePath#$to': entries.remove('$databasePath#$from'),
    };
    for (final MapEntry(:key, :value) in values.entries) {
      if (value != null) entries[key] = value;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastUnitsKey, jsonEncode(entries));
  }

  Future<Map<String, String>> _lastUnits() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      return Map<String, String>.from(
        jsonDecode(prefs.getString(_lastUnitsKey) ?? '{}') as Map,
      );
    } on Object {
      return {};
    }
  }
}
