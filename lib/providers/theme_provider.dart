import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  // شروع میں ایپ لائٹ موڈ (Light Mode) میں ہوگی
  bool _isDarkMode = false;

  // یہ فنکشن چیک کرے گا کہ اس وقت کون سا موڈ ایکٹو (Active) ہے
  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  // یہ فنکشن بٹن دبانے پر موڈ کو تبدیل (Toggle) کرے گا
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners(); // یہ پوری ایپ کی سکرینز کو اپ ڈیٹ کر دے گا
  }
}