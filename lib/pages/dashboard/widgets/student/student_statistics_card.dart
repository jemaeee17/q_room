import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentStatisticsCard extends StatefulWidget {
  const StudentStatisticsCard({super.key});

  @override
  State<StudentStatisticsCard> createState() => _StudentStatisticsCardState();
}

class _StudentStatisticsCardState extends State<StudentStatisticsCard> {
  final supabase = Supabase.instance.client;

  int lessonsCount = 0;
  int activitiesCount = 0;
  int quizzesCount = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchStatistics();
  }

  Future<void> fetchStatistics() async {
    try {
      final lessonsResponse = await supabase
          .from('lessons')
          .select()
          .count(CountOption.exact);

      final activitiesResponse = await supabase
          .from('activities')
          .select()
          .count(CountOption.exact);

      final quizzesResponse = await supabase
          .from('quizzes')
          .select()
          .count(CountOption.exact);

      setState(() {
        lessonsCount = lessonsResponse.count;
        activitiesCount = activitiesResponse.count;
        quizzesCount = quizzesResponse.count;

        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching statistics: $e');

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lessons Statistics',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 220,

            child: PieChart(
              PieChartData(
                centerSpaceRadius: 50,
                sectionsSpace: 4,

                sections: [
                  PieChartSectionData(
                    value: lessonsCount.toDouble(),
                    title: '$lessonsCount',
                    radius: 60,
                    color: Colors.blue,

                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),

                  PieChartSectionData(
                    value: activitiesCount.toDouble(),
                    title: '$activitiesCount',
                    radius: 60,
                    color: Colors.green,

                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  PieChartSectionData(
                    value: quizzesCount.toDouble(),
                    title: '$quizzesCount',
                    radius: 60,
                    color: Colors.orange,

                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildLegend(
                color: Colors.blue,
                label: 'Lessons ($lessonsCount)',
              ),

              _buildLegend(
                color: Colors.green,
                label: 'Activities ($activitiesCount)',
              ),

              _buildLegend(
                color: Colors.orange,
                label: 'Quizzes ($quizzesCount)',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegend({required Color color, required String label}) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,

          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: 6),

        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }
}
