import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/storage_keys.dart';

class CacheService {
  CacheService([SharedPreferences? prefs]) : _prefs = prefs;

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> writeString(String key, String value) async {
    final prefs = await _instance();
    await prefs.setString(key, value);
  }

  Future<String?> readString(String key) async {
    final prefs = await _instance();
    return prefs.getString(key);
  }

  Future<void> writeJson(String key, Object value) async {
    await writeString(key, jsonEncode(value));
  }

  Future<dynamic> readJson(String key) async {
    final raw = await readString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> remove(String key) async {
    final prefs = await _instance();
    await prefs.remove(key);
  }

  /// Clears cached API/session data while leaving non-sensitive UI preferences intact.
  Future<void> clearSessionCaches() async {
    final prefs = await _instance();
    await Future.wait([
      prefs.remove(StorageKeys.leadsCache),
      prefs.remove(StorageKeys.dashboardCache),
      prefs.remove(StorageKeys.userJson),
    ]);
  }

  Future<void> clearAll() async {
    final prefs = await _instance();
    await prefs.clear();
  }
}

final cacheServiceProvider = Provider<CacheService>((ref) => CacheService());
