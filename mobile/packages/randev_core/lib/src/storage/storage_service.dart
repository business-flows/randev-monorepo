import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';
import '../config/api_config.dart';

/// Hybrid storage service using GetStorage for auth tokens and Hive for structured cache
class StorageService extends GetxService {
  final Logger _logger = Logger();
  final GetStorage _secure = GetStorage();
  Box<dynamic>? _cacheBox;
  bool _initialized = false;

  // ─── Initialization ────────────────────────────────────────────────

  Future<StorageService> init() async {
    if (_initialized) return this;

    await GetStorage.init();
    await Hive.initFlutter();
    _cacheBox = await Hive.openBox('randev_cache');
    _initialized = true;
    _logger.i('StorageService initialized');
    return this;
  }

  // ─── Auth Token Management ─────────────────────────────────────────

  String? get accessToken => _secure.read<String?>('access_token');
  String? get refreshToken => _secure.read<String?>('refresh_token');

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _secure.write('access_token', accessToken);
    await _secure.write('refresh_token', refreshToken);
  }

  Future<void> clearTokens() async {
    await _secure.remove('access_token');
    await _secure.remove('refresh_token');
  }

  // ─── User Data ─────────────────────────────────────────────────────

  Map<String, dynamic>? get userData {
    final json = _secure.read<String?>('user_data');
    if (json == null) return null;
    try {
      return jsonDecode(json) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserData(Map<String, dynamic> data) async {
    await _secure.write('user_data', jsonEncode(data));
  }

  Future<void> clearUserData() async {
    await _secure.remove('user_data');
  }

  // ─── Cache Operations (Hive) ───────────────────────────────────────

  /// Get cached data with TTL check
  T? getCached<T>(String key, {Duration? maxAge}) {
    if (_cacheBox == null) return null;

    final entry = _cacheBox!.get(key);
    if (entry == null) return null;

    try {
      final cacheEntry = CacheEntry.fromMap(entry as Map<dynamic, dynamic>);
      final age = DateTime.now().difference(cacheEntry.timestamp);
      final ttl = maxAge ?? ApiConfig.cacheMaxAge;

      if (age > ttl) {
        // Cache expired
        _cacheBox!.delete(key);
        return null;
      }

      return cacheEntry.data as T;
    } catch (e) {
      _logger.w('Cache read error for key "$key": $e');
      return null;
    }
  }

  /// Set cached data
  Future<void> setCached<T>(String key, T data) async {
    if (_cacheBox == null) return;

    final entry = CacheEntry(
      data: data,
      timestamp: DateTime.now(),
    );
    await _cacheBox!.put(key, entry.toMap());
  }

  /// Check if cache entry exists and is valid
  bool isCacheValid(String key, {Duration? maxAge}) {
    return getCached(key, maxAge: maxAge) != null;
  }

  /// Remove specific cache entry
  Future<void> removeCache(String key) async {
    await _cacheBox?.delete(key);
  }

  /// Clear all cache
  Future<void> clearCache() async {
    await _cacheBox?.clear();
  }

  // ─── General Settings ──────────────────────────────────────────────

  T? getSetting<T>(String key, {T? defaultValue}) {
    return _secure.read<T?>(key) ?? defaultValue;
  }

  Future<void> setSetting<T>(String key, T value) async {
    await _secure.write(key, value);
  }

  // ─── Cleanup ───────────────────────────────────────────────────────

  Future<void> clearAll() async {
    await clearTokens();
    await clearUserData();
    await clearCache();
  }

  Future<void> dispose() async {
    await _cacheBox?.close();
  }
}

// ─── Cache Entry ────────────────────────────────────────────────────

class CacheEntry {
  final dynamic data;
  final DateTime timestamp;

  CacheEntry({required this.data, required this.timestamp});

  Map<String, dynamic> toMap() => {
        'data': data,
        'timestamp': timestamp.toIso8601String(),
      };

  factory CacheEntry.fromMap(Map<dynamic, dynamic> map) {
    return CacheEntry(
      data: map['data'],
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}
