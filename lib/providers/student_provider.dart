import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student.dart';
import '../providers/settings_provider.dart';

class StudentProvider with ChangeNotifier {
  final Map<int, List<Student>> _semesterStudents = {1: [], 2: []};

  List<Student> getStudents(int semester) => _semesterStudents[semester] ?? [];

  Future<void> loadStudents(int semester) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'students_sem$semester';
    final raw = prefs.getString(key);

    if (raw != null) {
      try {
        final List decoded = jsonDecode(raw);
        _semesterStudents[semester] = 
            decoded.map((e) => Student.fromJson(e)).toList();
      } catch (e) {
        print("Error loading students: $e");
        _semesterStudents[semester] = [];
      }
    } else {
      _semesterStudents[semester] = [];
    }

    notifyListeners();
  }

  Future<void> addStudent(int semester, Student student) async {
    if (_semesterStudents[semester] == null) {
      _semesterStudents[semester] = [];
    }

    _semesterStudents[semester]!.add(student);
    await _saveStudents(semester);
    notifyListeners();
  }

  Future<void> removeStudent(int semester, int index) async {
    if (_semesterStudents[semester] != null && 
        index < _semesterStudents[semester]!.length) {
      _semesterStudents[semester]!.removeAt(index);
      await _saveStudents(semester);
      notifyListeners();
    }
  }

  Future<void> _saveStudents(int semester) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'students_sem$semester';

    if (_semesterStudents[semester] != null) {
      final encoded = jsonEncode(
          _semesterStudents[semester]!.map((e) => e.toJson()).toList());
      await prefs.setString(key, encoded);
    }
  }

  // حساب المعدلات
  int calcRate1(Student s) => ((s.oral + s.homework + s.activity) / 2).ceil();
  int calcRate2(Student s) => ((s.study1 + s.study2) / 2).ceil();
  int calcWorkGrade(Student s) => ((calcRate1(s) + calcRate2(s)) / 2).ceil();
  int calcSemesterResult(Student s) => ((calcWorkGrade(s) + s.exam) / 2).ceil();
  int calcFinalResult(int sem1, int sem2) => ((sem1 + sem2) / 2).ceil();

  // إحصائيات الفصل
  double calculateAverage(int semester) {
    final students = _semesterStudents[semester] ?? [];
    if (students.isEmpty) return 0.0;

    final total = students.fold(0, (sum, s) => sum + calcSemesterResult(s));
    return total / students.length;
  }

  int calculatePassingCount(int semester) {
    final settings = SettingsProvider();
    return _semesterStudents[semester]!
        .where((s) => calcSemesterResult(s) >= settings.passingGrade)
        .length;
  }
}
