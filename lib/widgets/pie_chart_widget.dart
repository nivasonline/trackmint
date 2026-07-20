import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PieChartWidget extends StatelessWidget {
  const PieChartWidget({super.key, required this.data});

  final Map<String, double> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('No data yet'));
    }

    final sections = data.entries.toList();
    return SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          sections: List.generate(sections.length, (index) {
            final entry = sections[index];
            return PieChartSectionData(
              color: [
                Colors.blue,
                Colors.green,
                Colors.orange,
                Colors.red,
              ][index % 4],
              value: entry.value,
              title: entry.key,
              radius: 80,
            );
          }),
        ),
      ),
    );
  }
}
