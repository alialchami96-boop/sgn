import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_grades/providers/settings_provider.dart';
import 'package:student_grades/screens/student_input_screen.dart';
import 'package:student_grades/screens/results_screen.dart';
import 'package:student_grades/screens/settings_screen.dart';
import 'package:student_grades/screens/comparison_screen.dart';
import 'package:student_grades/generated/l10n.dart';

class SemesterSelectionScreen extends StatelessWidget {
  const SemesterSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.choose_semester),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${s.class_name}: ${settings.className}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                settings.updateSettings(currentSemester: 1);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const StudentInputScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              ),
              child: Text(
                s.first_semester,
                style: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                settings.updateSettings(currentSemester: 2);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ResultsScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              ),
              child: Text(
                s.second_semester,
                style: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ComparisonScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              ),
              child: Text(
                s.comparison_title,
                style: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              s.app_description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
