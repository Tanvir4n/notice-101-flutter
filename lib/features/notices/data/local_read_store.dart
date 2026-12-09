import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists per-notice read flags in [SharedPreferences] so read state survives
/// app restarts.
class LocalReadStore {
  LocalReadStore(this._prefs);

  static const String _storageKey = 'notice_101_read_flags_v1';

  final SharedPreferences _prefs;

  /// Loads the persisted map of `noticeId -> isRead`.
  Map<String, bool> loadReadFlags() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return <String, bool>{};
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return <String, bool>{};
      }
      return decoded.map(
        (key, value) => MapEntry(key, value == true),
      );
    } on FormatException {
      return <String, bool>{};
    }
  }

  /// Saves a single [id] read state.
  Future<void> setReadFlag(String id, bool isRead) async {
    final current = loadReadFlags();
    current[id] = isRead;
    await _prefs.setString(_storageKey, jsonEncode(current));
  }

  /// Saves multiple read flags at once.
  Future<void> setAllReadFlags(Iterable<String> ids, bool isRead) async {
    final current = loadReadFlags();
    for (final id in ids) {
      current[id] = isRead;
    }
    await _prefs.setString(_storageKey, jsonEncode(current));
  }

  /// Clears all persisted read flags.
  Future<void> clear() async {
    await _prefs.remove(_storageKey);
  }
}
