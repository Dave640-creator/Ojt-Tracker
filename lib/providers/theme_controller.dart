import 'package:flutter/material.dart';

/// All per-theme visual data in one place.
class AppTheme {
  final Color gradientStart;
  final Color gradientEnd;
  final Color primary;
  final ThemeData themeData;

  const AppTheme({
    required this.gradientStart,
    required this.gradientEnd,
    required this.primary,
    required this.themeData,
  });

  Decoration get backgroundDecoration => BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [gradientStart, gradientEnd],
        ),
      );
}

class ThemeController extends ChangeNotifier {
  String _themeName = 'Blue';

  static final Map<String, AppTheme> themes = {
    'Blue': AppTheme(
      gradientStart: const Color(0xFF1E88E5),
      gradientEnd: const Color(0xFF0D47A1),
      primary: const Color(0xFF1565C0),
      themeData: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1565C0),
        brightness: Brightness.light,
      ),
    ),
    'Dark': AppTheme(
      gradientStart: const Color(0xFF212121),
      gradientEnd: const Color(0xFF000000),
      primary: const Color(0xFF1565C0),
      themeData: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1565C0),
        brightness: Brightness.dark,
      ),
    ),
    'Purple': AppTheme(
      gradientStart: const Color(0xFF7B1FA2),
      gradientEnd: const Color(0xFF4A148C),
      primary: Colors.deepPurple,
      themeData: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.light,
      ),
    ),
    'Teal': AppTheme(
      gradientStart: const Color(0xFF00897B),
      gradientEnd: const Color(0xFF004D40),
      primary: Colors.teal,
      themeData: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
    ),
  };

  AppTheme get current => themes[_themeName]!;
  ThemeData get theme => current.themeData;
  String get themeName => _themeName;

  void setTheme(String name) {
    if (!themes.containsKey(name) || _themeName == name) return;
    _themeName = name;
    notifyListeners();
  }
}
