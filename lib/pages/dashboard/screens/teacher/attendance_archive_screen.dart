import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:q_room/services/attendance_service.dart';
import 'package:q_room/pages/dashboard/screens/teacher/attendance_dates_screen.dart';
import 'package:q_room/core/constants/app_colors.dart';

class AttendanceArchiveScreen extends StatefulWidget {
  final String grade;
  final String section;

  const AttendanceArchiveScreen({
    super.key,
    required this.grade,
    required this.section,
  });

  @override
  State<AttendanceArchiveScreen> createState() =>
      _AttendanceArchiveScreenState();
}

class _AttendanceArchiveScreenState extends State<AttendanceArchiveScreen> {
  final AttendanceService attendanceService = AttendanceService();

  late Future<List<Map<String, dynamic>>> attendanceFuture;

  @override
  void initState() {
    super.initState();

    attendanceFuture = attendanceService.getStudentsAttendance(
      grade: widget.grade,
      section: widget.section,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Attendance Archive"),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),

      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: attendanceFuture,

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final records = snapshot.data ?? [];

          Map<String, List<Map<String, dynamic>>> groupedMonths = {};

          for (var item in records) {
            final date = DateTime.parse(item['scanned_at']).toLocal();

            final monthKey = DateFormat('MMMM yyyy').format(date);

            groupedMonths.putIfAbsent(monthKey, () => []);

            groupedMonths[monthKey]!.add(item);
          }

          final months = groupedMonths.keys.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),

            itemCount: months.length,

            itemBuilder: (context, index) {
              final month = months[index];

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_month),

                  title: Text(month),

                  trailing: const Icon(Icons.arrow_forward_ios),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AttendanceDatesScreen(
                          month: month,
                          records: groupedMonths[month]!,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
