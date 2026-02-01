import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  MaterialColor _primaryColor = Colors.blue;

  bool get isDarkMode => _isDarkMode;
  MaterialColor get primaryColor => _primaryColor;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  ThemeData get lightTheme => ThemeData(
        brightness: Brightness.light,
        primarySwatch: _primaryColor,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(backgroundColor: _primaryColor),
      );

  ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        primarySwatch: _primaryColor,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: AppBarTheme(backgroundColor: _primaryColor),
      );

  ThemeProvider() {
    loadTheme();
  }

  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    saveTheme();
    notifyListeners();
  }

  void changeColor(MaterialColor color) {
    _primaryColor = color;
    saveTheme();
    notifyListeners();
  }

  Future<void> saveTheme() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('darkMode', _isDarkMode);
    prefs.setInt('color', _primaryColor.value);
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('darkMode') ?? false;
    int? colorValue = prefs.getInt('color');

    if (colorValue != null) {
      _primaryColor = Colors.primaries.firstWhere(
        (c) => c.value == colorValue,
        orElse: () => Colors.blue,
      );
    }
    notifyListeners();
  }
}
