import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:student_grades/providers/student_provider.dart';
import 'package:student_grades/providers/settings_provider.dart';
import 'package:flutter/material.dart' as material;
import 'package:student_grades/generated/l10n.dart';

Future<void> exportToPDF(material.BuildContext context, int semester) async {
  final settings = material.Provider.of<SettingsProvider>(context, listen: false);
  final studentProv = material.Provider.of<StudentProvider>(context, listen: false);
  final students = studentProv.getStudents(semester);
  final s = S.of(context);

  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Header(
              level: 0,
              child: pw.Text('${s.grades_report} - ${s.semester} $semester',
                  style: const pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            ),
            pw.SizedBox(height: 10),
            pw.Text('${s.class_name}: ${settings.className}'),
            pw.Text('${s.date}: ${DateTime.now().toString().substring(0, 10)}'),
            pw.Divider(),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              context: context,
              headers: [
                s.name,
                s.oral,
                s.homework,
                s.activity,
                s.study1,
                s.study2,
                s.work_grade,
                s.exam,
                s.semester_result,
                s.status
              ],
              data: students.map((student) {
                final work = studentProv.calcWorkGrade(student);
                final sem = studentProv.calcSemesterResult(student);
                final passed = sem >= settings.passingGrade;

                return [
                  student.name,
                  student.oral.toString(),
                  student.homework.toString(),
                  student.activity.toString(),
                  student.study1.toString(),
                  student.study2.toString(),
                  work.toString(),
                  student.exam.toString(),
                  sem.toString(),
                  passed ? s.passed : s.failed
                ];
              }).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
              cellAlignment: pw.Alignment.center,
              cellPadding: const pw.EdgeInsets.all(5),
            ),
            pw.SizedBox(height: 30),
            pw.Text('${s.average_grade}: ${studentProv.calculateAverage(semester).toStringAsFixed(1)}'),
            pw.Text('${s.passing_students}: ${studentProv.calculatePassingCount(semester)}'),
            pw.Text('${s.failing_students}: ${students.length - studentProv.calculatePassingCount(semester)}'),
          ],
        );
      },
    ),
  );

  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
  );
}
