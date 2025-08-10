import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_grades/models/student.dart';
import 'package:student_grades/providers/student_provider.dart';
import 'package:student_grades/providers/settings_provider.dart';
import 'package:student_grades/screens/results_screen.dart';
import 'package:student_grades/generated/l10n.dart';

class StudentInputScreen extends StatefulWidget {
  const StudentInputScreen({super.key});

  @override
  _StudentInputScreenState createState() => _StudentInputScreenState();
}

class _StudentInputScreenState extends State<StudentInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, String> _data = {};
  final s = S.current;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final studentProv = context.watch<StudentProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(s.add_student)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField(
                label: s.student_name,
                field: 'name',
                isNumber: false,
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: _buildTextField(
                    label: s.oral_grade,
                    field: 'oral',
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: _buildTextField(
                    label: s.homework_grade,
                    field: 'homework',
                  )),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: _buildTextField(
                    label: s.activity_grade,
                    field: 'activity',
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: _buildTextField(
                    label: s.study1_grade,
                    field: 'study1',
                  )),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: _buildTextField(
                    label: s.study2_grade,
                    field: 'study2',
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: _buildTextField(
                    label: s.exam_grade,
                    field: 'exam',
                  )),
                ],
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => _submitForm(context, studentProv, settings),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(s.add_student, style: const TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({required String label, required String field, bool isNumber = true}) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        filled: true,
      ),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      onSaved: (v) => _data[field] = v!,
      validator: (v) {
        if (v == null || v.isEmpty) {
          return s.field_required;
        }
        if (isNumber) {
          final value = int.tryParse(v);
          if (value == null) {
            return s.enter_valid_number;
          } else if (value < 0 || value > 100) {
            return s.grade_range_error;
          }
        }
        return null;
      },
    );
  }

  void _submitForm(BuildContext context, StudentProvider studentProv, SettingsProvider settings) {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final student = Student(
        name: _data['name']!,
        oral: int.parse(_data['oral']!),
        homework: int.parse(_data['homework']!),
        activity: int.parse(_data['activity']!),
        study1: int.parse(_data['study1']!),
        study2: int.parse(_data['study2']!),
        exam: int.parse(_data['exam']!),
      );

      studentProv.addStudent(settings.currentSemester, student);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ResultsScreen()),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.student_added_success)),
      );
    }
  }
}
