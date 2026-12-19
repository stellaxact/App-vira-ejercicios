import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences no inicializado');
});

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final value = prefs.getString(AppConstants.prefThemeMode);
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(AppConstants.prefThemeMode, value);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class AccentColorController extends Notifier<Color> {
  @override
  Color build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final value = prefs.getInt(AppConstants.prefAccentColor);
    if (value == null) return const Color(0xFF1F6FF0);
    return Color(value);
  }

  Future<void> setAccent(Color color) async {
    state = color;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(AppConstants.prefAccentColor, color.toARGB32());
  }

  Future<void> reset() async {
    state = const Color(0xFF1F6FF0);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(AppConstants.prefAccentColor);
  }
}

final accentColorProvider = NotifierProvider<AccentColorController, Color>(
  AccentColorController.new,
);

const List<Color> kAccentChoices = [
  Color(0xFF2786F7),
  Color(0xFF35D39A),
  Color(0xFF4FE3FF),
  Color(0xFFFF6B4F),
  Color(0xFFFFD84F),
  Color(0xFFB44FFF),
  Color(0xFF4F8DFF),
];
