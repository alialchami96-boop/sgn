import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:student_grades/providers/student_provider.dart';
import 'package:student_grades/providers/settings_provider.dart';
import 'package:student_grades/widgets/student_table.dart';
import 'package:student_grades/utils/pdf_export.dart';
import 'package:student_grades/utils/share_utils.dart';
import 'package:student_grades/generated/l10n.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  int _currentSemester = 1;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final studentProv = context.watch<StudentProvider>();
    final students = studentProv.getStudents(_currentSemester);
    final s = S.of(context);

    final passingCount = studentProv.calculatePassingCount(_currentSemester);
    final failingCount = students.length - passingCount;
    final average = studentProv.calculateAverage(_currentSemester);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.results_title),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StudentInputScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => exportToPDF(context, _currentSemester),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => shareResults(context, _currentSemester),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: Text(s.first_semester),
                  selected: _currentSemester == 1,
                  onSelected: (selected) {
                    setState(() {
                      _currentSemester = 1;
                    });
                  },
                ),
                const SizedBox(width: 20),
                ChoiceChip(
                  label: Text(s.second_semester),
                  selected: _currentSemester == 2,
                  onSelected: (selected) {
                    setState(() {
                      _currentSemester = 2;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (students.isNotEmpty) ...[
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      StudentTable(semester: _currentSemester),
                      const SizedBox(height: 20),
                      _buildStatisticsCard(
                        title: s.statistics,
                        passing: passingCount,
                        failing: failingCount,
                        average: average,
                        s: s,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 250,
                        child: SfCartesianChart(
                          title: ChartTitle(text: s.grades_distribution),
                          legend: Legend(isVisible: true),
                          series: <CartesianSeries>[
                            ColumnSeries<Map<String, dynamic>, String>(
                              dataSource: [
                                {'category': s.passing, 'value': passingCount},
                                {'category': s.failing, 'value': failingCount},
                              ],
                              xValueMapper: (data, _) => data['category'],
                              yValueMapper: (data, _) => data['value'],
                              name: s.students,
                              color: Colors.blue,
                            )
                          ],
                          primaryXAxis: CategoryAxis(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.school, size: 80, color: Colors.grey),
                      const SizedBox(height: 20),
                      Text(
                        s.no_students_message,
                        style: const TextStyle(fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const StudentInputScreen()),
                        ),
                        child: Text(s.add_first_student),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCard({
    required String title,
    required int passing,
    required int failing,
    required double average,
    required S s,
  }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(s.total_students),
                Text('${passing + failing}'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(s.passing_students),
                Text('$passing'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(s.failing_students),
                Text('$failing'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(s.average_grade),
                Text(average.toStringAsFixed(1)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
