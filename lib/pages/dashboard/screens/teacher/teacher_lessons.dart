import 'package:flutter/material.dart';
import 'package:q_room/core/constants/app_colors.dart';
import 'package:q_room/pages/dashboard/screens/teacher/teacher_quizzes_screen.dart';
import 'package:q_room/services/activity_log_service.dart';
import 'package:q_room/data/models/activity_log_model.dart';
import 'package:q_room/pages/dashboard/screens/teacher/teacher_content_screen.dart';
import 'package:q_room/pages/dashboard/screens/teacher/teacher_attendance_screen.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:q_room/core/constants/app_images.dart';

class TeacherLessons extends StatefulWidget {
  const TeacherLessons({super.key});

  @override
  State<TeacherLessons> createState() => _TeacherLessonsState();
}

class _TeacherLessonsState extends State<TeacherLessons> {
  final activityLogService = ActivityLogService();

  late Future<List<ActivityLog>> activitiesFuture;

  @override
  void initState() {
    super.initState();
    activitiesFuture = activityLogService.getLogs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 280,
                    width: double.infinity,
                    child: Image.asset(
                      AppImages.teacherDashboardImage,
                      fit: BoxFit.cover,
                    ),
                  ),

                  Container(
                    height: 280,
                    width: double.infinity,
                    color: Colors.black.withValues(alpha: .45),
                  ),

                  const Positioned.fill(
                    child: Center(
                      child: Text(
                        "My Lessons",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Quick Options",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    _buildGridOptions(context),

                    const SizedBox(height: 10),

                    const Text(
                      "Notifications / Activities",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 10),

                    _buildNotificationsCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridOptions(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: [
        _OptionCard(
          title: "Lessons",
          icon: Icons.menu_book,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TeacherContentScreen(type: 'lesson'),
              ),
            );
          },
        ),
        _OptionCard(
          title: "Activities",
          icon: Icons.assignment,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TeacherContentScreen(type: 'activity'),
              ),
            );
          },
        ),
        _OptionCard(
          title: "Quizzes",
          icon: Icons.quiz,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TeacherQuizzesScreen()),
            );
          },
        ),
        _OptionCard(
          title: "Attendance",
          icon: Icons.check_circle,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TeacherAttendanceScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildNotificationsCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Recent",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () {},
                  child: const Text(
                    "Show All",
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            FutureBuilder<List<ActivityLog>>(
              future: activitiesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Text("Error: ${snapshot.error}");
                }

                final activities = snapshot.data ?? [];
                if (activities.isEmpty) {
                  return const Text("No recent activity");
                }
                return Column(
                  children: activities.map((item) {
                    final timeAgo = timeago.format(item.createdAt);

                    String text;

                    switch (item.type) {
                      case 'lesson':
                        text = "Lesson '${item.title}' uploaded";
                        break;
                      case 'activity':
                        text = "Activity '${item.title}' uploaded";
                        break;
                      case 'quiz':
                      default:
                        text = "Quiz '${item.title}' created";
                    }

                    return _notificationItem(
                      "$text (Grade ${item.grade ?? '-'} - Section ${item.section ?? '-'})",
                      timeAgo,
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _notificationItem(String text, String timeAgo) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.notifications, size: 18, color: Colors.blue),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text),
                Text(
                  timeAgo,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _OptionCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  String _getImage() {
    switch (title) {
      case "Lessons":
        return AppImages.studentLessons;

      case "Activities":
        return AppImages.studentActivities;

      case "Quizzes":
        return AppImages.studentQuizzes;

      case "Attendance":
        return AppImages.studentAttendance;

      default:
        return AppImages.studentLessons;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: InkWell(
        onTap: onTap,

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 90,
              width: double.infinity,

              child: Image.asset(_getImage(), fit: BoxFit.contain),
            ),

            Padding(
              padding: const EdgeInsets.all(10),

              child: Center(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
