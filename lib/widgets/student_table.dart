import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_grades/providers/student_provider.dart';
import 'package:student_grades/providers/settings_provider.dart';
import 'package:student_grades/generated/l10n.dart';

class StudentTable extends StatelessWidget {
  final int semester;

  const StudentTable({super.key, required this.semester});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final prov = context.watch<StudentProvider>();
    final list = prov.getStudents(semester);
    final s = S.of(context);

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text(s.name)),
              DataColumn(label: Text(s.oral)),
              DataColumn(label: Text(s.homework)),
              DataColumn(label: Text(s.activity)),
              DataColumn(label: Text(s.study1)),
              DataColumn(label: Text(s.study2)),
              DataColumn(label: Text(s.work_grade)),
              DataColumn(label: Text(s.exam)),
              DataColumn(label: Text(s.semester_result)),
              DataColumn(label: Text(s.status)),
              DataColumn(label: Text(s.actions)),
            ],
            rows: list.asMap().entries.map((entry) {
              final index = entry.key;
              final s = entry.value;
              final work = prov.calcWorkGrade(s);
              final sem = prov.calcSemesterResult(s);
              final passed = sem >= settings.passingGrade;

              return DataRow(
                color: MaterialStateProperty.resolveWith<Color?>(
                  (Set<MaterialState> states) {
                    if (states.contains(MaterialState.selected)) {
                      return Theme.of(context).colorScheme.primary.withOpacity(0.08);
                    }
                    return passed ? Colors.green.shade50 : Colors.red.shade50;
                  },
                ),
                cells: [
                  DataCell(Text(s.name)),
                  DataCell(Text('${s.oral}')),
                  DataCell(Text('${s.homework}')),
                  DataCell(Text('${s.activity}')),
                  DataCell(Text('${s.study1}')),
                  DataCell(Text('${s.study2}')),
                  DataCell(Text('$work')),
                  DataCell(Text('${s.exam}')),
                  DataCell(Text('$sem', style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: passed ? Colors.green : Colors.red,
                  ))),
                  DataCell(
                    passed 
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.cancel, color: Colors.red)
                  ),
                  DataCell(
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteStudent(context, index),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _deleteStudent(BuildContext context, int index) {
    final prov = Provider.of<StudentProvider>(context, listen: false);
    final s = S.of(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.confirm_delete),
        content: Text(s.delete_confirmation_message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () {
              prov.removeStudent(semester, index);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(content: Text(s.student_deleted)),
              );
            },
            child: Text(s.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
