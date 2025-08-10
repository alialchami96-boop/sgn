import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:student_grades/providers/settings_provider.dart';
import 'package:student_grades/providers/student_provider.dart';
import 'package:student_grades/generated/l10n.dart';
import 'package:student_grades/utils/pdf_export.dart';
import 'package:student_grades/utils/share_utils.dart';

class ComparisonScreen extends StatelessWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final studentProv = Provider.of<StudentProvider>(context);
    final s = S.of(context);

    final sem1Students = studentProv.getStudents(1);
    final sem2Students = studentProv.getStudents(2);

    final sem1Avg = studentProv.calculateAverage(1);
    final sem2Avg = studentProv.calculateAverage(2);
    final finalAvg = (sem1Avg + sem2Avg) / 2;

    final sem1Passing = studentProv.calculatePassingCount(1);
    final sem2Passing = studentProv.calculatePassingCount(2);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.comparison_title),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => exportToPDF(context, 1),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => shareResults(context, 1),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(s.comparison_title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatCard(s.first_semester, sem1Avg.toStringAsFixed(1)), 
                        _buildStatCard(s.second_semester, sem2Avg.toStringAsFixed(1)), 
                        _buildStatCard(s.final_average, finalAvg.toStringAsFixed(1)), 
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SfCartesianChart(
                primaryXAxis: CategoryAxis(title: AxisTitle(text: s.semesters)),
                primaryYAxis: NumericAxis(title: AxisTitle(text: s.average_grade)),
                series: <ChartSeries>[
                  ColumnSeries<Map, String>(
                    dataSource: [
                      {'semester': s.first_semester, 'average': sem1Avg},
                      {'semester': s.second_semester, 'average': sem2Avg},
                      {'semester': s.final_average, 'average': finalAvg},
                    ],
                    xValueMapper: (data, _) => data['semester'],
                    yValueMapper: (data, _) => data['average'],
                    name: s.average_grade,
                    color: Colors.blue,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SfCartesianChart(
                primaryXAxis: CategoryAxis(title: AxisTitle(text: s.semesters)),
                primaryYAxis: NumericAxis(title: AxisTitle(text: s.students_count)),
                series: <ChartSeries>[
                  ColumnSeries<Map, String>(
                    dataSource: [
                      {'semester': s.first_semester, 'passing': sem1Passing, 'failing': sem1Students.length - sem1Passing},
                      {'semester': s.second_semester, 'passing': sem2Passing, 'failing': sem2Students.length - sem2Passing},
                    ],
                    xValueMapper: (data, _) => data['semester'],
                    yValueMapper: (data, _) => data['passing'],
                    name: s.passing_students,
                    color: Colors.green,
                  ),
                  ColumnSeries<Map, String>(
                    dataSource: [
                      {'semester': s.first_semester, 'passing': sem1Passing, 'failing': sem1Students.length - sem1Passing},
                      {'semester': s.second_semester, 'passing': sem2Passing, 'failing': sem2Students.length - sem2Passing},
                    ],
                    xValueMapper: (data, _) => data['semester'],
                    yValueMapper: (data, _) => data['failing'],
                    name: s.failing_students,
                    color: Colors.red,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
