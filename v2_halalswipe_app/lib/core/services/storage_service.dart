import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;
  final Map<String, dynamic> _memoryCache = {};

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      // Fallback to in-memory cache if shared preferences fails
    }
  }

  Future<void> write(String key, dynamic value) async {
    _memoryCache[key] = value;
    if (_prefs != null) {
      if (value is String) {
        await _prefs!.setString(key, value);
      } else if (value is bool) {
        await _prefs!.setBool(key, value);
      } else if (value is int) {
        await _prefs!.setInt(key, value);
      } else if (value is double) {
        await _prefs!.setDouble(key, value);
      } else if (value is List<String>) {
        await _prefs!.setStringList(key, value);
      }
    }
  }

  T? read<T>(String key) {
    if (_prefs != null && _prefs!.containsKey(key)) {
      final val = _prefs!.get(key);
      if (val is T) return val;
    }
    final memVal = _memoryCache[key];
    if (memVal is T) return memVal;
    return null;
  }

  Future<void> remove(String key) async {
    _memoryCache.remove(key);
    if (_prefs != null) {
      await _prefs!.remove(key);
    }
  }

  Future<void> clear() async {
    _memoryCache.clear();
    if (_prefs != null) {
      await _prefs!.clear();
    }
  }

  // Common Storage Keys
  static const String tokenKey = 'user_auth_token';
  static const String userIdKey = 'user_account_id';
  static const String userGenderKey = 'user_gender_key';
  static const String userDataKey = 'user_data_json';
  static const String themeKey = 'app_theme_mode';
  static const String firstTimeKey = 'is_first_time_launch';

  // Auth Helpers
  Future<void> saveToken(String token) async => write(tokenKey, token);
  String? getToken() => read<String>(tokenKey);
  Future<void> removeToken() async => remove(tokenKey);
  bool get hasToken {
    final token = getToken();
    return token != null && token.trim().isNotEmpty;
  }

  Future<void> saveUserId(String id) async => write(userIdKey, id);
  String? getUserId() => read<String>(userIdKey);

  Future<void> saveUserGender(String gender) async => write(userGenderKey, gender);
  String? getUserGender() => read<String>(userGenderKey);

  Future<void> clearSession() async {
    await remove(tokenKey);
    await remove(userIdKey);
    await remove(userGenderKey);
    await remove(userDataKey);
  }
}
