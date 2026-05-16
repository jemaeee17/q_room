import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class StatsCard extends StatelessWidget {
  final int studentCount;
  final int lessonCount;
  final int activityCount;
  final int quizCount;

  const StatsCard({
    super.key,
    required this.studentCount,
    required this.lessonCount,
    required this.activityCount,
    required this.quizCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Statistics",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 220,
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 3,
                      centerSpaceRadius: 45,
                      sections: [
                        PieChartSectionData(
                          value: studentCount.toDouble(),
                          color: Colors.blue,
                          title: '$studentCount',
                          radius: 55,
                        ),

                        PieChartSectionData(
                          value: lessonCount.toDouble(),
                          color: Colors.green,
                          title: '$lessonCount',
                          radius: 55,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        PieChartSectionData(
                          value: quizCount.toDouble(),
                          color: Colors.orange,
                          title: '$quizCount',
                          radius: 55,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        PieChartSectionData(
                          value: activityCount.toDouble(),
                          color: Colors.purple,
                          title: '$activityCount',
                          radius: 55,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 20),

                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      ChartLegend(color: Colors.blue, label: "Students"),

                      SizedBox(height: 14),

                      ChartLegend(color: Colors.green, label: "Lessons"),

                      SizedBox(height: 14),

                      ChartLegend(color: Colors.orange, label: "Quizzes"),

                      SizedBox(height: 14),

                      ChartLegend(color: Colors.purple, label: "Activities"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChartLegend extends StatelessWidget {
  final Color color;
  final String label;

  const ChartLegend({super.key, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),

        const SizedBox(width: 10),

        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }
}
