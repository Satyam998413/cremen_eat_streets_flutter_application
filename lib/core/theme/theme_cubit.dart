import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.light);

  static const _storageKey = 'cremen_theme_mode';

  Future<void> loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_storageKey);
      if (saved == 'dark') {
        emit(ThemeMode.dark);
      } else {
        emit(ThemeMode.light);
      }
    } catch (_) {}
  }

  Future<void> toggleTheme(bool isDark) async {
    final next = isDark ? ThemeMode.dark : ThemeMode.light;
    emit(next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, isDark ? 'dark' : 'light');
    } catch (_) {}
  }
}
