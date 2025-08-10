import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  String _className = 'الصف الأول';
  int _passingGrade = 50;
  bool _isDarkMode = false;
  int _currentSemester = 1;

  String get className => _className;
  int get passingGrade => _passingGrade;
  bool get isDarkMode => _isDarkMode;
  int get currentSemester => _currentSemester;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _className = prefs.getString('className') ?? _className;
    _passingGrade = prefs.getInt('passingGrade') ?? _passingGrade;
    _isDarkMode = prefs.getBool('isDarkMode') ?? _isDarkMode;
    _currentSemester = prefs.getInt('currentSemester') ?? _currentSemester;
    notifyListeners();
  }

  Future<void> updateSettings({
    String? className,
    int? passingGrade,
    bool? isDarkMode,
    int? currentSemester,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (className != null) {
      _className = className;
      await prefs.setString('className', className);
    }

    if (passingGrade != null) {
      _passingGrade = passingGrade;
      await prefs.setInt('passingGrade', passingGrade);
    }

    if (isDarkMode != null) {
      _isDarkMode = isDarkMode;
      await prefs.setBool('isDarkMode', isDarkMode);
    }

    if (currentSemester != null) {
      _currentSemester = currentSemester;
      await prefs.setInt('currentSemester', currentSemester);
    }

    notifyListeners();
  }
}
