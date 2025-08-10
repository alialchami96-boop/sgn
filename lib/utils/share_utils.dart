import 'package:share_plus/share_plus.dart';
import 'package:student_grades/providers/student_provider.dart';
import 'package:student_grades/providers/settings_provider.dart';
import 'package:student_grades/generated/l10n.dart';

Future<void> shareResults(BuildContext context, int semester) async {
  final settings = Provider.of<SettingsProvider>(context, listen: false);
  final studentProv = Provider.of<StudentProvider>(context, listen: false);
  final students = studentProv.getStudents(semester);
  final s = S.of(context);

  final passingCount = studentProv.calculatePassingCount(semester);
  final failingCount = students.length - passingCount;
  final average = studentProv.calculateAverage(semester);

  String text = '${s.grades_report} - ${s.semester} $semester\n\n';
  text += '${s.class_name}: ${settings.className}\n';
  text += '${s.date}: ${DateTime.now().toString().substring(0, 10)}\n\n';

  text += '${s.students_list}:\n';
  text += '--------------------------------\n';

  for (var student in students) {
    final work = studentProv.calcWorkGrade(student);
    final sem = studentProv.calcSemesterResult(student);
    final passed = sem >= settings.passingGrade;

    text += '${s.name}: ${student.name}\n';
    text += '${s.work_grade}: $work, ${s.exam}: ${student.exam}, ${s.semester_result}: $sem\n';
    text += '${s.status}: ${passed ? s.passed : s.failed}\n';
    text += '--------------------------------\n';
  }

  text += '\n${s.statistics}:\n';
  text += '${s.total_students}: ${students.length}\n';
  text += '${s.passing_students}: $passingCount\n';
  text += '${s.failing_students}: $failingCount\n';
  text += '${s.average_grade}: ${average.toStringAsFixed(1)}';

  await Share.share(text, subject: '${s.grades_report} - ${settings.className}');
}
