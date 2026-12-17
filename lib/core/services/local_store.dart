import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Almacenamiento local simple basado en JSON (funciona en Android y Web).
/// Sirve como persistencia offline/local mientras se conecta Supabase.
class LocalStore {
  LocalStore(this._prefs);
  final SharedPreferences _prefs;

  static const kProfile = 'vyro_profile';
  static const kWorkoutSessions = 'vyro_workout_sessions';
  static const kCustomRoutines = 'vyro_custom_routines';
  static const kFavoriteExercises = 'vyro_fav_exercises';
  static const kFavoriteRoutines = 'vyro_fav_routines';
  static const kMealEntries = 'vyro_meal_entries';
  static const kWaterMl = 'vyro_water_ml'; // map date->ml
  static const kWeightHistory = 'vyro_weight_history';
  static const kXP = 'vyro_xp';
  static const kUnlockedBadges = 'vyro_badges';
  static const kCompletedMissions = 'vyro_missions_done'; // map date->list
  static const kStreak = 'vyro_streak';
  static const kLastActiveDate = 'vyro_last_active_date';
  static const kPosts = 'vyro_posts';
  static const kActiveWorkoutDraft = 'vyro_active_workout_draft';

  /// Removes personal app data while retaining theme and onboarding settings.
  Future<void> clearPersonalData() async {
    const keys = [
      kProfile,
      kWorkoutSessions,
      kCustomRoutines,
      kFavoriteExercises,
      kFavoriteRoutines,
      kMealEntries,
      kWaterMl,
      kWeightHistory,
      kXP,
      kUnlockedBadges,
      kCompletedMissions,
      kStreak,
      kLastActiveDate,
      kPosts,
      kActiveWorkoutDraft,
    ];
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  Future<void> saveJson(String key, Map<String, dynamic> value) async {
    await _prefs.setString(key, jsonEncode(value));
  }

  Map<String, dynamic>? readJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      return null;
    }
    return null;
  }

  Future<void> saveJsonList(
    String key,
    List<Map<String, dynamic>> value,
  ) async {
    await _prefs.setString(key, jsonEncode(value));
  }

  List<Map<String, dynamic>> readJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  Future<void> saveStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);
  List<String> readStringList(String key) => _prefs.getStringList(key) ?? [];

  Future<void> saveInt(String key, int value) => _prefs.setInt(key, value);
  int readInt(String key, [int def = 0]) => _prefs.getInt(key) ?? def;

  Future<void> saveString(String key, String value) =>
      _prefs.setString(key, value);
  String? readString(String key) => _prefs.getString(key);

  Future<void> remove(String key) => _prefs.remove(key);
}
