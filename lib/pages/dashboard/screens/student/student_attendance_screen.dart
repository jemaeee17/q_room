import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:q_room/providers/attendance_provider.dart';
import 'package:q_room/core/constants/app_colors.dart';

class StudentAttendanceScreen extends ConsumerWidget {
  const StudentAttendanceScreen({super.key});

  Color getStatusColor(String status) {
    switch (status) {
      case "Present":
        return Colors.green;
      case "Late":
        return Colors.orange;
      case "Absent":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceAsync = ref.watch(studentAttendanceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Attendance"),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),

      body: attendanceAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
        data: (attendance) {
          if (attendance.isEmpty) {
            return const Center(child: Text("No attendance records"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: attendance.length,

            itemBuilder: (context, index) {
              final item = attendance[index];
              final status = item['status'];
              final scannedAt = DateTime.parse(item['scanned_at']);
              final formattedDate = DateFormat(
                'MMMM d, yyyy • h:mm a',
              ).format(scannedAt);
              final teacher = item['teacher'];
              final teacherName = teacher?['name'] ?? "Unknown Teacher";
              final color = getStatusColor(status);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withValues(alpha: .15),
                    child: Icon(Icons.calendar_today, color: color),
                  ),

                  title: Text(status),

                  subtitle: Text("$formattedDate\nTeacher: $teacherName"),

                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
