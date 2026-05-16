import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:q_room/pages/dashboard/screens/teacher/attendance_day_screen.dart';
import 'package:q_room/core/constants/app_colors.dart';

class AttendanceDatesScreen extends StatelessWidget {
  final String month;
  final List<Map<String, dynamic>> records;

  const AttendanceDatesScreen({
    super.key,
    required this.month,
    required this.records,
  });

  @override
  Widget build(BuildContext context) {
    Map<String, List<Map<String, dynamic>>> groupedDates = {};

    for (var item in records) {
      final date = DateTime.parse(item['scanned_at']);

      final dateKey = DateFormat('MMMM d, yyyy').format(date);

      groupedDates.putIfAbsent(dateKey, () => []);

      groupedDates[dateKey]!.add(item);
    }

    final dates = groupedDates.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(month),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(16),

        itemCount: dates.length,

        itemBuilder: (context, index) {
          final date = dates[index];

          return Card(
            child: ListTile(
              leading: const Icon(Icons.today),

              title: Text(date),

              trailing: const Icon(Icons.arrow_forward_ios),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AttendanceDayScreen(
                      date: date,
                      records: groupedDates[date]!,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
