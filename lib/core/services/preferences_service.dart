import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:staylive_mobile_app/features/sharing/models/sharing_models.dart';
import 'package:staylive_mobile_app/models/user_model.dart';

class PreferencesService {
  static const String keyDndSchedule = 'settings_dnd_schedule';
  static const String keyPrivacyChecks = 'settings_privacy_checks';
  static const String keyLanguageCode = 'settings_language_code';
  static const String keyLanguageLabel = 'settings_language_label';
  static const String keyCachedUser = 'auth_cached_user';
  static const String keySharingGroups = 'sharing_groups';
  static const String keyCachedFriendsPrefix = 'auth_cached_friends';
  static const String keyCachedNotificationsPrefix =
      'auth_cached_notifications';
  static const String keyCachedHabitsPrefix = 'auth_cached_habits';
  static const String keyInternetAvailable = 'connection_internet_available';
  static const String keyDatabaseAvailable = 'connection_database_available';
  static const String keyLastApiErrorType = 'connection_last_api_error_type';
  static const String keyLastApiErrorMessage =
      'connection_last_api_error_message';

  static const String defaultDndSchedule = 'Otomatis hening 22:00 – 06:00 WIB';
  static const String defaultLanguageCode = 'ID';
  static const String defaultLanguageLabel = 'Bahasa Indonesia (Utama)';
  static const Map<String, bool> defaultPrivacyChecks = {
    'Hanya Teman Disetujui (Aktif)': true,
    'Anggota Grup BesokAja': false,
    'Hanya Saya': false,
  };

  static PreferencesService _instance = PreferencesService();
  static PreferencesService get instance => _instance;

  SharedPreferences? _prefs;

  PreferencesService({this._prefs});

  /// Menginisialisasi singleton `PreferencesService` sebelum `runApp`.
  static Future<PreferencesService> init() async {
    final prefs = await SharedPreferences.getInstance();
    _instance = PreferencesService(prefs: prefs);
    return _instance;
  }

  /// Mengganti singleton (berguna untuk pengujian unit/widget).
  static void setInstanceForTest(PreferencesService service) {
    _instance = service;
  }

  bool get isInitialized => _prefs != null;

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  // ==========================================
  // PENGATURAN (SETTINGS)
  // ==========================================

  String getDndSchedule() {
    return _prefs?.getString(keyDndSchedule) ?? defaultDndSchedule;
  }

  Future<bool> setDndSchedule(String schedule) async {
    final prefs = await _ensurePrefs();
    return prefs.setString(keyDndSchedule, schedule);
  }

  Map<String, bool> getPrivacyChecks() {
    final raw = _prefs?.getString(keyPrivacyChecks);
    if (raw == null || raw.isEmpty) {
      return Map<String, bool>.from(defaultPrivacyChecks);
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final result = Map<String, bool>.from(defaultPrivacyChecks);
        for (final key in result.keys) {
          final value = decoded[key];
          if (value is bool) {
            result[key] = value;
          }
        }
        return result;
      }
    } catch (_) {
      // Gunakan default jika data tersimpan tidak valid
    }

    return Map<String, bool>.from(defaultPrivacyChecks);
  }

  Future<bool> setPrivacyChecks(Map<String, bool> checks) async {
    final prefs = await _ensurePrefs();
    return prefs.setString(keyPrivacyChecks, jsonEncode(checks));
  }

  ({String code, String label}) getLanguage() {
    final code = _prefs?.getString(keyLanguageCode) ?? defaultLanguageCode;
    final label = _prefs?.getString(keyLanguageLabel) ?? defaultLanguageLabel;
    return (code: code, label: label);
  }

  Future<bool> setLanguage({
    required String code,
    required String label,
  }) async {
    final prefs = await _ensurePrefs();
    final savedCode = await prefs.setString(keyLanguageCode, code);
    final savedLabel = await prefs.setString(keyLanguageLabel, label);
    return savedCode && savedLabel;
  }

  // ==========================================
  // CACHE SESI PENGGUNA (AUTH)
  // ==========================================

  UserModel? getCachedUser() {
    final raw = _prefs?.getString(keyCachedUser);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserModel.fromJson(decoded);
      }
    } catch (_) {
      // Abaikan cache rusak
    }

    return null;
  }

  Future<bool> setCachedUser(UserModel user) async {
    final prefs = await _ensurePrefs();
    return prefs.setString(keyCachedUser, jsonEncode(user.toJson()));
  }

  Future<bool> clearCachedUser() async {
    final prefs = await _ensurePrefs();
    return prefs.remove(keyCachedUser);
  }

  // ==========================================
  // STATUS KONEKSI DAN DATABASE
  // ==========================================

  Future<bool> setInternetAvailable(bool isAvailable) async {
    final prefs = await _ensurePrefs();
    return prefs.setBool(keyInternetAvailable, isAvailable);
  }

  bool? isInternetAvailable() => _prefs?.getBool(keyInternetAvailable);

  Future<bool> setDatabaseAvailable(bool isAvailable) async {
    final prefs = await _ensurePrefs();
    return prefs.setBool(keyDatabaseAvailable, isAvailable);
  }

  bool? isDatabaseAvailable() => _prefs?.getBool(keyDatabaseAvailable);

  Future<bool> setLastApiError({
    required String type,
    required String message,
  }) async {
    final prefs = await _ensurePrefs();
    final savedType = await prefs.setString(keyLastApiErrorType, type);
    final savedMessage = await prefs.setString(keyLastApiErrorMessage, message);
    return savedType && savedMessage;
  }

  ({String type, String message})? getLastApiError() {
    final type = _prefs?.getString(keyLastApiErrorType);
    final message = _prefs?.getString(keyLastApiErrorMessage);
    if (type == null || message == null) return null;
    return (type: type, message: message);
  }

  Future<bool> clearLastApiError() async {
    final prefs = await _ensurePrefs();
    final removedType = await prefs.remove(keyLastApiErrorType);
    final removedMessage = await prefs.remove(keyLastApiErrorMessage);
    return removedType && removedMessage;
  }

  // ==========================================
  // CACHE DATA SAAT OFFLINE
  // ==========================================

  String _userKey(String prefix, int userId) => '$prefix:$userId';

  Future<bool> setCachedFriends(int userId, List<dynamic> friends) async {
    final prefs = await _ensurePrefs();
    return prefs.setString(
      _userKey(keyCachedFriendsPrefix, userId),
      jsonEncode(friends),
    );
  }

  List<dynamic>? getCachedFriends(int userId) {
    final raw = _prefs?.getString(_userKey(keyCachedFriendsPrefix, userId));
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded;
    } catch (_) {}
    return null;
  }

  Future<bool> setCachedNotifications(
    int userId,
    List<dynamic> notifications,
  ) async {
    final prefs = await _ensurePrefs();
    return prefs.setString(
      _userKey(keyCachedNotificationsPrefix, userId),
      jsonEncode(notifications),
    );
  }

  List<dynamic>? getCachedNotifications(int userId) {
    final raw = _prefs?.getString(
      _userKey(keyCachedNotificationsPrefix, userId),
    );
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded;
    } catch (_) {}
    return null;
  }

  String _habitKey(int userId, String selectedDate) =>
      '$keyCachedHabitsPrefix:$userId:$selectedDate';

  Future<bool> setCachedHabits(
    int userId,
    String selectedDate,
    List<Map<String, dynamic>> habits,
  ) async {
    final prefs = await _ensurePrefs();
    return prefs.setString(_habitKey(userId, selectedDate), jsonEncode(habits));
  }

  List<Map<String, dynamic>>? getCachedHabits(int userId, String selectedDate) {
    final raw = _prefs?.getString(_habitKey(userId, selectedDate));
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    } catch (_) {}
    return null;
  }

  // ==========================================
  // GRUP BERBAGI (SHARING)
  // ==========================================

  List<SharingGroup>? getSharingGroups() {
    final raw = _prefs?.getString(keySharingGroups);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => SharingGroup.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {
      // Gunakan data default jika cache rusak
    }

    return null;
  }

  Future<bool> setSharingGroups(List<SharingGroup> groups) async {
    final prefs = await _ensurePrefs();
    final payload = groups.map((g) => g.toJson()).toList();
    return prefs.setString(keySharingGroups, jsonEncode(payload));
  }
}
