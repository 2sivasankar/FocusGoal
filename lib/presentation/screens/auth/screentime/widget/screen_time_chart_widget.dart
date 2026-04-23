//ScreenTimeChartWidget.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ScreenTimeChartWidget extends StatelessWidget {
  final List<String> dates; // ["2025-11-20", "2025-11-21", ...]
  final List<double> hours; // [2.5, 3.0, 1.2, ...]

  const ScreenTimeChartWidget({
    super.key,
    required this.dates,
    required this.hours,
  });

  String formatLabel(String date) {
    final parts = date.split("-");
    return "${parts[1]}-${parts[2]}"; // MM-DD
  }

  @override
  Widget build(BuildContext context) {
    if (dates.isEmpty || hours.isEmpty) {
      return const Center(child: Text("No data available"));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Screen Time (Last 7 Days)",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        SizedBox(
          height: 260,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              barGroups: List.generate(hours.length, (i) {
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: hours[i],
                      width: 18,
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ],
                );
              }),

              // ------ Bottom labels ------
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      int i = value.toInt();
                      if (i >= 0 && i < dates.length) {
                        return Text(
                          formatLabel(dates[i]),
                          style: const TextStyle(fontSize: 10),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ),

                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) => Text("${value.toInt()}h"),
                  ),
                ),
              ),

              gridData: FlGridData(show: true),
              borderData: FlBorderData(show: false),
            ),
          ),
        ),
      ],
    );
  }
}
