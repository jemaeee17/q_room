import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:q_room/services/attendance_service.dart';
import 'package:q_room/pages/dashboard/screens/teacher/attendance_archive_screen.dart';
import 'package:q_room/core/constants/app_colors.dart';

class AttendanceStudentsScreen extends StatefulWidget {
  final String grade;
  final String section;

  const AttendanceStudentsScreen({
    super.key,
    required this.grade,
    required this.section,
  });

  @override
  State<AttendanceStudentsScreen> createState() =>
      _AttendanceStudentsScreenState();
}

class _AttendanceStudentsScreenState extends State<AttendanceStudentsScreen> {
  final AttendanceService attendanceService = AttendanceService();

  int _visibleCount = 10;

  late Future<List<Map<String, dynamic>>> attendanceFuture;

  String _getInitials(String name) {
    final parts = name.trim().split(' ');

    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }

    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  void initState() {
    super.initState();

    attendanceFuture = attendanceService.getTodayStudentsAttendance(
      grade: widget.grade,
      section: widget.section,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Grade ${widget.grade} - ${widget.section}'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AttendanceArchiveScreen(
                    grade: widget.grade,
                    section: widget.section,
                  ),
                ),
              );
            },

            child: const Text(
              "Archive",

              style: TextStyle(
                color: AppColors.primaryText,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),

      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: attendanceFuture,
        builder: (context, snapshot) {
          print(snapshot.connectionState);

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final students = snapshot.data ?? [];

          if (students.isEmpty) {
            return const Center(child: Text('No attendance yet'));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),

                  itemCount: _visibleCount > students.length
                      ? students.length
                      : _visibleCount,

                  itemBuilder: (context, index) {
                    final item = students[index];

                    final profile = item['profiles'];

                    final scannedAt = DateTime.parse(item['scanned_at']);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),

                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.blue,

                            backgroundImage:
                                profile['avatar_url'] != null &&
                                    profile['avatar_url'].toString().isNotEmpty
                                ? NetworkImage(profile['avatar_url'])
                                : null,

                            child:
                                profile['avatar_url'] == null ||
                                    profile['avatar_url'].toString().isEmpty
                                ? Text(
                                    _getInitials(profile['name']),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  profile['name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  DateFormat(
                                    'EEEE, MMM d, y • hh:mm a',
                                  ).format(scannedAt),

                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: .1),
                              borderRadius: BorderRadius.circular(8),
                            ),

                            child: Text(
                              item['status'],
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              if (students.length > 10)
                Align(
                  alignment: Alignment.centerRight,

                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        if (_visibleCount >= students.length) {
                          _visibleCount = 10;
                        } else {
                          _visibleCount += 10;

                          if (_visibleCount > students.length) {
                            _visibleCount = students.length;
                          }
                        }
                      });
                    },

                    child: Text(
                      _visibleCount >= students.length
                          ? "Show Less"
                          : "Show More",
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
