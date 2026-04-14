import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PrefsStore {
  PrefsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _profileKey = 'profile';
  static const _hydrationKey = 'hydration_state';
  static const _reminderKey = 'reminder_settings';
  static const _onboardingCompleteKey = 'onboarding_complete';
  static const _goalMetDaysKey = 'goal_met_days';

  Map<String, dynamic>? getProfileJson() => _getJson(_profileKey);
  Future<void> setProfileJson(Map<String, dynamic> json) async {
    await _setJson(_profileKey, json);
  }

  Map<String, dynamic>? getHydrationJson() => _getJson(_hydrationKey);
  Future<void> setHydrationJson(Map<String, dynamic> json) async {
    await _setJson(_hydrationKey, json);
  }

  Map<String, dynamic>? getReminderJson() => _getJson(_reminderKey);
  Future<void> setReminderJson(Map<String, dynamic> json) async {
    await _setJson(_reminderKey, json);
  }

  bool getOnboardingComplete() =>
      _prefs.getBool(_onboardingCompleteKey) ?? false;
  Future<void> setOnboardingComplete(bool complete) async {
    await _prefs.setBool(_onboardingCompleteKey, complete);
  }

  List<String> getGoalMetDays() {
    final list = _prefs.getStringList(_goalMetDaysKey) ?? const <String>[];
    return List<String>.from(list);
  }

  Future<void> addGoalMetDay(String dayYmd) async {
    final trimmed = dayYmd.trim();
    if (trimmed.isEmpty) return;

    final current = getGoalMetDays();
    if (current.contains(trimmed)) return;
    current.add(trimmed);
    current.sort();
    await _prefs.setStringList(_goalMetDaysKey, current);
  }

  static const _historyKey = 'hydration_history';

  Map<String, int> getHistory() {
    final raw = _prefs.getString(_historyKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  Future<void> setHistory(Map<String, int> history) async {
    await _prefs.setString(_historyKey, jsonEncode(history));
  }

  Map<String, dynamic>? _getJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return null;
    return decoded;
  }

  Future<void> _setJson(String key, Map<String, dynamic> json) async {
    await _prefs.setString(key, jsonEncode(json));
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
