import 'package:flutter/foundation.dart';
import 'package:staylive_mobile_app/core/services/preferences_service.dart';
import 'package:staylive_mobile_app/core/services/user_api_service.dart';

class SettingsProvider with ChangeNotifier {
  final PreferencesService _prefs;
  final UserApiService _userApi;

  int? _currentUserId;
  late String _dndSchedule;
  late Map<String, bool> _privacyChecks;
  late String _selectedLanguageCode;
  late String _selectedLanguageLabel;

  SettingsProvider({
    PreferencesService? preferencesService,
    UserApiService? userApi,
  }) : _prefs = preferencesService ?? PreferencesService.instance,
       _userApi = userApi ?? UserApiService() {
    _load();
  }

  String get dndSchedule => _dndSchedule;
  Map<String, bool> get privacyChecks => Map.unmodifiable(_privacyChecks);
  String get selectedLanguageCode => _selectedLanguageCode;
  String get selectedLanguageLabel => _selectedLanguageLabel;

  String get privacySummary {
    final active = _privacyChecks.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    if (active.isEmpty) return 'Belum ada opsi dipilih';
    return active.join(', ');
  }

  void syncUser(int? userId) {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
  }

  void _load() {
    _dndSchedule = _prefs.getDndSchedule();
    _privacyChecks = _prefs.getPrivacyChecks();
    final lang = _prefs.getLanguage();
    _selectedLanguageCode = lang.code;
    _selectedLanguageLabel = lang.label;
  }

  void reloadFromPreferences() {
    _load();
    notifyListeners();
  }

  Future<void> fetchSettings([int? userId]) async {
    final targetUserId = userId ?? _currentUserId;
    if (targetUserId == null) return;

    try {
      final remote = await _userApi.getSettings(targetUserId);
      if (remote == null) return;

      final dnd = remote['dnd_schedule']?.toString();
      if (dnd != null && dnd.isNotEmpty) {
        _dndSchedule = dnd;
        await _prefs.setDndSchedule(dnd);
      }

      final rawPrivacy = remote['privacy_checks'];
      if (rawPrivacy is Map) {
        final merged = Map<String, bool>.from(
          PreferencesService.defaultPrivacyChecks,
        );
        for (final key in merged.keys) {
          final v = rawPrivacy[key];
          if (v is bool) merged[key] = v;
        }
        _privacyChecks = merged;
        await _prefs.setPrivacyChecks(merged);
      }

      final code = remote['language_code']?.toString();
      final label = remote['language_label']?.toString();
      if (code != null && label != null && code.isNotEmpty && label.isNotEmpty) {
        _selectedLanguageCode = code;
        _selectedLanguageLabel = label;
        await _prefs.setLanguage(code: code, label: label);
      }

      notifyListeners();
    } catch (_) {
      // Keep the locally cached settings already loaded by _load().
      notifyListeners();
    }
  }

  Future<void> _pushSettingsToBackend() async {
    final userId = _currentUserId;
    if (userId == null) return;
    await _userApi.updateSettings(
      userId: userId,
      dndSchedule: _dndSchedule,
      privacyChecks: _privacyChecks,
      languageCode: _selectedLanguageCode,
      languageLabel: _selectedLanguageLabel,
    );
  }

  Future<void> setDndSchedule(String schedule) async {
    if (_dndSchedule == schedule) return;
    _dndSchedule = schedule;
    notifyListeners();
    await _prefs.setDndSchedule(schedule);
    await _pushSettingsToBackend();
  }

  Future<void> setLanguage({
    required String code,
    required String label,
  }) async {
    if (_selectedLanguageCode == code && _selectedLanguageLabel == label) {
      return;
    }
    _selectedLanguageCode = code;
    _selectedLanguageLabel = label;
    notifyListeners();
    await _prefs.setLanguage(code: code, label: label);
    await _pushSettingsToBackend();
  }

  Future<void> togglePrivacyOption(String key, bool value) async {
    if (key == 'Hanya Saya' && value) {
      for (final k in _privacyChecks.keys) {
        _privacyChecks[k] = k == 'Hanya Saya';
      }
    } else {
      _privacyChecks[key] = value;
      if (value) {
        _privacyChecks['Hanya Saya'] = false;
      }
    }
    notifyListeners();
    await _prefs.setPrivacyChecks(_privacyChecks);
    await _pushSettingsToBackend();
  }
}
