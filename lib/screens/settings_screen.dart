import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_grades/providers/settings_provider.dart';
import 'package:student_grades/generated/l10n.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final classController = TextEditingController(text: settings.className);
    final passController = TextEditingController(text: '${settings.passingGrade}');
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.settings_title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: classController,
              decoration: InputDecoration(
                labelText: s.class_name,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.class_),
              ),
              onChanged: (v) => settings.updateSettings(className: v),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: passController,
              decoration: InputDecoration(
                labelText: s.passing_grade,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.grade),
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) {
                if (v.isNotEmpty) {
                  settings.updateSettings(passingGrade: int.tryParse(v) ?? 50);
                }
              },
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              title: Text(s.dark_mode),
              value: settings.isDarkMode,
              onChanged: (v) => settings.updateSettings(isDarkMode: v),
              secondary: const Icon(Icons.dark_mode),
            ),
            const SizedBox(height: 30),
            Text(
              s.app_info,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Text(
              "Student Grades v1.0\n© 2023 Bakkar",
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
