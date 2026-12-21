import 'package:flutter/foundation.dart';
import 'package:staylive_mobile_app/core/services/preferences_service.dart';

class SettingsProvider with ChangeNotifier {
  final PreferencesService _prefs;

  late String _dndSchedule;
  late Map<String, bool> _privacyChecks;
  late String _selectedLanguageCode;
  late String _selectedLanguageLabel;

  SettingsProvider({PreferencesService? preferencesService})
    : _prefs = preferencesService ?? PreferencesService.instance {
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

  Future<void> setDndSchedule(String schedule) async {
    if (_dndSchedule == schedule) return;
    _dndSchedule = schedule;
    notifyListeners();
    await _prefs.setDndSchedule(schedule);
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
  }
}
