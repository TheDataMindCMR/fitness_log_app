import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PieChartWidget extends StatelessWidget {
  final Map<String, double> data;

  const PieChartWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final totalCalories = data.values.fold(0.0, (a, b) => a + b);

    return data.isEmpty
        ? const Center(child: Text("Aucune activité"))
        : PieChart(
            PieChartData(
              sections: data.entries.map((entry) {
                final percentage = (entry.value / totalCalories) * 100;
                return PieChartSectionData(
                  color: _getSportColor(entry.key),
                  value: entry.value,
                  title: '${percentage.toStringAsFixed(1)}%',
                  radius: 60,
                  titleStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
              sectionsSpace: 2,
              centerSpaceRadius: 40,
            ),
          );
  }

  // Couleur par type d'activité
  
}
Color _getSportColor(String activityType) {
  switch (activityType.toLowerCase()) {
    case 'cardio':
      return Colors.red;
    case 'musculation':
      return Colors.blue;
    case 'marche':
      return Colors.green;
    case 'course':
      return Colors.orange;
    case 'yoga':
      return Colors.purple;
    default:
      return Colors.grey;
  }
}
