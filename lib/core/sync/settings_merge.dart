import 'dart:convert';

/// Settings that describe a device rather than the library: where it syncs
/// to, and how it locks.
const _deviceSections = {'backup', 'security'};

/// Combines two versions of a library's settings. A setting changed on both
/// sides stays the way it is here; none of them is worth a question.
Map<String, Object?> mergeSettings({
  required Map<String, Object?> base,
  required Map<String, Object?> local,
  required Map<String, Object?> remote,
  Map<String, Map<int, int>> movedIds = const {},
}) {
  final here = _followMovedIds(local, movedIds);
  final merged = _merge(
    _withoutDevice(base),
    _withoutDevice(here),
    _withoutDevice(remote),
  );
  return {
    ...merged,
    for (final section in _deviceSections)
      if (local.containsKey(section)) section: local[section],
  };
}

/// Whether two versions differ in anything that belongs to the library.
bool settingsDiffer(Map<String, Object?> a, Map<String, Object?> b) =>
    !_equal(_withoutDevice(a), _withoutDevice(b));

Map<String, Object?> _withoutDevice(Map<String, Object?> settings) => {
  for (final MapEntry(:key, :value) in settings.entries)
    if (!_deviceSections.contains(key)) key: value,
};

Map<String, Object?> _merge(
  Map<String, Object?> base,
  Map<String, Object?> local,
  Map<String, Object?> remote,
) {
  final result = <String, Object?>{};
  for (final key in {...local.keys, ...remote.keys}) {
    final (was, here, server) = (base[key], local[key], remote[key]);
    if (here is Map && server is Map) {
      result[key] = _merge(
        was is Map ? Map.from(was) : const {},
        Map.from(here),
        Map.from(server),
      );
    } else {
      final value = _equal(was, here) ? server : here;
      if (value != null) result[key] = value;
    }
  }
  return result;
}

/// Settings name school years and groups by id.
Map<String, Object?> _followMovedIds(
  Map<String, Object?> settings,
  Map<String, Map<int, int>> movedIds,
) {
  final years = movedIds['school_years_table'] ?? const <int, int>{};
  final groups = movedIds['groups_table'] ?? const <int, int>{};
  final result = {...settings};
  if (settings['schoolYears'] case final Map<Object?, Object?> section) {
    final id = section['activeId'];
    result['schoolYears'] = {...section, 'activeId': ?(years[id] ?? id)};
  }
  if (settings['studentPicker'] case final Map<Object?, Object?> section) {
    result['studentPicker'] = {
      for (final MapEntry(:key, :value) in section.entries)
        '$key': value is Map
            ? {
                for (final MapEntry(:key, :value) in value.entries)
                  _movedGroupKey('$key', groups): value,
              }
            : value,
    };
  }
  return result;
}

String _movedGroupKey(String key, Map<int, int> groups) {
  const prefix = 'group_';
  if (!key.startsWith(prefix)) return key;
  final id = int.tryParse(key.substring(prefix.length));
  return groups.containsKey(id) ? '$prefix${groups[id]}' : key;
}

bool _equal(Object? a, Object? b) {
  if (a is Map && b is Map) {
    return a.length == b.length &&
        a.keys.every((key) => b.containsKey(key) && _equal(a[key], b[key]));
  }
  return jsonEncode(a) == jsonEncode(b);
}
