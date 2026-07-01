import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  final SharedPreferences? _prefs;
  
  // In-memory fallback if SharedPreferences is null or fails
  final Map<String, dynamic> _mem = {};

  StorageService(this._prefs);

  // Key Constants
  static const String _keyFocusDuration = 'focus_duration';
  static const String _keyShortBreak = 'short_break';
  static const String _keyLongBreak = 'long_break';
  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyVibrationEnabled = 'vibration_enabled';
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyProfileName = 'profile_name';
  static const String _keyProfileAvatarIndex = 'profile_avatar_index';
  static const String _keyJoinDate = 'profile_join_date';
  static const String _keyStreakCount = 'streak_count';
  static const String _keyLastActiveDate = 'last_active_date';
  static const String _keyUnlockedAchievements = 'unlocked_achievements';
  static const String _keySessionHistory = 'session_history';

  // --- Theme & Settings ---
  bool get darkMode => _prefs?.getBool(_keyDarkMode) ?? (_mem[_keyDarkMode] as bool? ?? true);
  set darkMode(bool value) {
    _prefs?.setBool(_keyDarkMode, value);
    _mem[_keyDarkMode] = value;
  }

  int get focusDuration => _prefs?.getInt(_keyFocusDuration) ?? (_mem[_keyFocusDuration] as int? ?? 25);
  set focusDuration(int value) {
    _prefs?.setInt(_keyFocusDuration, value);
    _mem[_keyFocusDuration] = value;
  }

  int get shortBreakDuration => _prefs?.getInt(_keyShortBreak) ?? (_mem[_keyShortBreak] as int? ?? 5);
  set shortBreakDuration(int value) {
    _prefs?.setInt(_keyShortBreak, value);
    _mem[_keyShortBreak] = value;
  }

  int get longBreakDuration => _prefs?.getInt(_keyLongBreak) ?? (_mem[_keyLongBreak] as int? ?? 15);
  set longBreakDuration(int value) {
    _prefs?.setInt(_keyLongBreak, value);
    _mem[_keyLongBreak] = value;
  }

  bool get soundEnabled => _prefs?.getBool(_keySoundEnabled) ?? (_mem[_keySoundEnabled] as bool? ?? true);
  set soundEnabled(bool value) {
    _prefs?.setBool(_keySoundEnabled, value);
    _mem[_keySoundEnabled] = value;
  }

  bool get vibrationEnabled => _prefs?.getBool(_keyVibrationEnabled) ?? (_mem[_keyVibrationEnabled] as bool? ?? true);
  set vibrationEnabled(bool value) {
    _prefs?.setBool(_keyVibrationEnabled, value);
    _mem[_keyVibrationEnabled] = value;
  }

  // --- Profile ---
  String get profileName => _prefs?.getString(_keyProfileName) ?? (_mem[_keyProfileName] as String? ?? 'Focus Learner');
  set profileName(String value) {
    _prefs?.setString(_keyProfileName, value);
    _mem[_keyProfileName] = value;
  }

  int get profileAvatarIndex => _prefs?.getInt(_keyProfileAvatarIndex) ?? (_mem[_keyProfileAvatarIndex] as int? ?? 0);
  set profileAvatarIndex(int value) {
    _prefs?.setInt(_keyProfileAvatarIndex, value);
    _mem[_keyProfileAvatarIndex] = value;
  }

  String get joinDate {
    String? dateStr = _prefs?.getString(_keyJoinDate) ?? _mem[_keyJoinDate] as String?;
    if (dateStr == null) {
      dateStr = DateTime.now().toIso8601String().split('T')[0];
      _prefs?.setString(_keyJoinDate, dateStr);
      _mem[_keyJoinDate] = dateStr;
    }
    return dateStr;
  }

  // --- Streaks ---
  int get streakCount => _prefs?.getInt(_keyStreakCount) ?? (_mem[_keyStreakCount] as int? ?? 0);
  set streakCount(int value) {
    _prefs?.setInt(_keyStreakCount, value);
    _mem[_keyStreakCount] = value;
  }

  String? get lastActiveDate => _prefs?.getString(_keyLastActiveDate) ?? _mem[_keyLastActiveDate] as String?;
  set lastActiveDate(String? value) {
    if (value != null) {
      _prefs?.setString(_keyLastActiveDate, value);
      _mem[_keyLastActiveDate] = value;
    } else {
      _prefs?.remove(_keyLastActiveDate);
      _mem.remove(_keyLastActiveDate);
    }
  }

  // --- Achievements ---
  List<String> get unlockedAchievements {
    return _prefs?.getStringList(_keyUnlockedAchievements) ?? List<String>.from(_mem[_keyUnlockedAchievements] ?? []);
  }

  void unlockAchievement(String id) {
    List<String> current = unlockedAchievements;
    if (!current.contains(id)) {
      current.add(id);
      _prefs?.setStringList(_keyUnlockedAchievements, current);
      _mem[_keyUnlockedAchievements] = current;
    }
  }

  // --- Session History ---
  List<Map<String, dynamic>> getSessionHistory() {
    final String? data = _prefs?.getString(_keySessionHistory) ?? _mem[_keySessionHistory] as String?;
    if (data == null) return [];
    try {
      final List<dynamic> list = jsonDecode(data);
      return list.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      return [];
    }
  }

  void saveSession(Map<String, dynamic> session) {
    final List<Map<String, dynamic>> history = getSessionHistory();
    history.add(session);
    final jsonStr = jsonEncode(history);
    _prefs?.setString(_keySessionHistory, jsonStr);
    _mem[_keySessionHistory] = jsonStr;
  }

  void clearSessionHistory() {
    _prefs?.remove(_keySessionHistory);
    _prefs?.setInt(_keyStreakCount, 0);
    _prefs?.remove(_keyLastActiveDate);
    _prefs?.remove(_keyUnlockedAchievements);
    _mem.clear();
  }

  void checkAndUpdateStreak() {
    final String todayStr = DateTime.now().toIso8601String().split('T')[0];
    final String? lastActive = lastActiveDate;

    if (lastActive == null) {
      streakCount = 1;
      lastActiveDate = todayStr;
    } else if (lastActive != todayStr) {
      final DateTime today = DateTime.parse(todayStr);
      final DateTime last = DateTime.parse(lastActive);
      final int diffInDays = today.difference(last).inDays;

      if (diffInDays == 1) {
        streakCount = streakCount + 1;
        lastActiveDate = todayStr;
      } else if (diffInDays > 1) {
        streakCount = 1;
        lastActiveDate = todayStr;
      }
    }
  }
}
