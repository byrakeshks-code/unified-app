import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

/// Thin wrapper over Hive boxes used for favorites, downloads, preferences,
/// render history, and device token persistence. Keep the API intentionally
/// tiny so we can swap to Isar or drift later without touching callers.
class LocalStore {
  LocalStore._();
  static final LocalStore instance = LocalStore._();

  static const _kvBox = 'kv';
  static const _favoritesBox = 'favorites';
  static const _downloadsBox = 'downloads';
  static const _renderHistoryBox = 'render_history';

  static const _keyDeviceUuid = 'device_uuid';
  static const _keyDeviceToken = 'device_token';
  static const _keyPreferences = 'preferences';

  Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(_kvBox),
      Hive.openBox<String>(_favoritesBox),
      Hive.openBox<String>(_downloadsBox),
      Hive.openBox<String>(_renderHistoryBox),
    ]);
  }

  Box get _kv => Hive.box(_kvBox);

  // --- Device identity ---
  String? get deviceUuid => _kv.get(_keyDeviceUuid) as String?;
  Future<void> setDeviceUuid(String v) => _kv.put(_keyDeviceUuid, v);

  String? get deviceToken => _kv.get(_keyDeviceToken) as String?;
  Future<void> setDeviceToken(String v) => _kv.put(_keyDeviceToken, v);

  // --- Preferences ---
  Map<String, dynamic> get preferences {
    final raw = _kv.get(_keyPreferences);
    if (raw is String && raw.isNotEmpty) {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    }
    return const {};
  }

  Future<void> setPreferences(Map<String, dynamic> prefs) =>
      _kv.put(_keyPreferences, jsonEncode(prefs));

  // --- Favorites ---
  Box<String> get _favorites => Hive.box<String>(_favoritesBox);
  List<Map<String, dynamic>> favorites() => _favorites.values
      .map((s) => Map<String, dynamic>.from(jsonDecode(s) as Map))
      .toList();
  bool isFavorite(String type, int id) => _favorites.containsKey('$type:$id');
  Future<void> toggleFavorite(String type, int id, Map<String, dynamic> data) async {
    final key = '$type:$id';
    if (_favorites.containsKey(key)) {
      await _favorites.delete(key);
    } else {
      await _favorites.put(key, jsonEncode({...data, 'type': type, 'id': id, 'added_at': DateTime.now().toIso8601String()}));
    }
  }

  // --- Downloads ---
  Box<String> get _downloads => Hive.box<String>(_downloadsBox);
  List<Map<String, dynamic>> downloads() => _downloads.values
      .map((s) => Map<String, dynamic>.from(jsonDecode(s) as Map))
      .toList();
  Future<void> recordDownload(Map<String, dynamic> record) async {
    await _downloads.put('${record['type']}:${record['id']}', jsonEncode(record));
  }

  // --- Render history ---
  Box<String> get _renders => Hive.box<String>(_renderHistoryBox);
  List<Map<String, dynamic>> renderHistory() => _renders.values
      .map((s) => Map<String, dynamic>.from(jsonDecode(s) as Map))
      .toList();
  Future<void> recordRender(Map<String, dynamic> record) async {
    await _renders.put(DateTime.now().microsecondsSinceEpoch.toString(), jsonEncode(record));
  }

  // --- Backup/Restore ---
  Map<String, dynamic> export() => {
        'preferences': preferences,
        'favorites': favorites(),
        'downloads': downloads(),
        'render_history': renderHistory(),
        'exported_at': DateTime.now().toIso8601String(),
      };

  Future<void> import(Map<String, dynamic> data) async {
    if (data['preferences'] is Map) {
      await setPreferences(Map<String, dynamic>.from(data['preferences'] as Map));
    }
    if (data['favorites'] is List) {
      await _favorites.clear();
      for (final f in (data['favorites'] as List)) {
        final m = Map<String, dynamic>.from(f as Map);
        await _favorites.put('${m['type']}:${m['id']}', jsonEncode(m));
      }
    }
    if (data['downloads'] is List) {
      await _downloads.clear();
      for (final d in (data['downloads'] as List)) {
        final m = Map<String, dynamic>.from(d as Map);
        await _downloads.put('${m['type']}:${m['id']}', jsonEncode(m));
      }
    }
  }

  Future<void> clearCache() async {
    await _renders.clear();
  }
}
