import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _darkModeKey = 'darkMode';

  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  Future<void> loadThemePreference() async {
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();

    _isDarkMode =
        preferences.getBool(_darkModeKey) ?? false;

    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();

    final SharedPreferences preferences =
        await SharedPreferences.getInstance();

    await preferences.setBool(
      _darkModeKey,
      value,
    );
  }
}