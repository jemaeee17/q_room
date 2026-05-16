import 'package:flutter/material.dart';
import 'package:q_room/pages/dashboard/screens/teacher/attendance_students_screen.dart';
import 'package:q_room/services/attendance_service.dart';
import 'package:q_room/core/constants/app_colors.dart';

class TeacherAttendanceScreen extends StatefulWidget {
  const TeacherAttendanceScreen({super.key});

  @override
  State<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  final AttendanceService attendanceService = AttendanceService();

  late Future<Map<String, Map<String, List<Map<String, dynamic>>>>>
  groupedAttendance;

  @override
  void initState() {
    super.initState();

    groupedAttendance = attendanceService.getGroupedAttendance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text('Attendance Management'),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),

      body: FutureBuilder<Map<String, Map<String, List<Map<String, dynamic>>>>>(
        future: groupedAttendance,

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final data = snapshot.data ?? {};

          if (data.isEmpty) {
            return const Center(child: Text('No attendance records yet'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),

            children: [
              const Text(
                'Manage your attendance here',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              ...data.entries.map((gradeEntry) {
                final grade = gradeEntry.key;
                final sections = gradeEntry.value;

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),

                    childrenPadding: const EdgeInsets.only(bottom: 10),

                    title: Text(
                      'Grade $grade',

                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    children: sections.entries.map((sectionEntry) {
                      final section = sectionEntry.key;

                      return ListTile(
                        leading: const Icon(Icons.groups, color: Colors.blue),

                        title: Text('Section $section'),

                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),

                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AttendanceStudentsScreen(
                                grade: grade,
                                section: section,
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
