import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:q_room/core/constants/app_colors.dart';
import 'package:q_room/core/constants/app_images.dart';
import 'package:q_room/providers/student_dashboard_provider.dart';
import 'package:q_room/data/models/student_params.dart';
import 'package:q_room/pages/dashboard/screens/student/student_lessons_list_screen.dart';
import 'package:q_room/pages/dashboard/screens/student/student_quizzes_list_screen.dart';
import 'package:q_room/pages/dashboard/screens/student/student_activities_list_screen.dart';
import 'package:q_room/pages/dashboard/screens/student/student_attendance_screen.dart';

class StudentLessons extends ConsumerWidget {
  const StudentLessons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supabase = Supabase.instance.client;

    final user = supabase.auth.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("User not logged in")));
    }

    return FutureBuilder(
      future: supabase
          .from('profiles')
          .select('grade_level, section')
          .eq('id', user.id)
          .single(),

      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final profile = snapshot.data!;

        final grade = profile['grade_level'];
        final section = profile['section'];

        final dashboardAsync = ref.watch(
          studentDashboardProvider(
            StudentParams(grade: grade, section: section, studentId: user.id),
          ),
        );

        return dashboardAsync.when(
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),

          error: (e, _) => Scaffold(body: Center(child: Text("Error: $e"))),

          data: (data) {
            final recentItems = List<Map<String, dynamic>>.from(data['recent']);
            final quizzes = List<Map<String, dynamic>>.from(data['quizzes']);
            final activities = List<Map<String, dynamic>>.from(
              data['activities'],
            );

            List<Map<String, dynamic>> upcomingTasks = [];

            final now = DateTime.now();

            for (var q in quizzes) {
              if (q['due_date'] != null) {
                final due = DateTime.parse(q['due_date']);

                if (due.isAfter(now)) {
                  upcomingTasks.add({
                    'title': q['title'],
                    'due_date': q['due_date'],
                    'type': 'Quiz',
                  });
                }
              }
            }

            for (var a in activities) {
              if (a['due_date'] != null) {
                final due = DateTime.parse(a['due_date']);

                if (due.isAfter(now)) {
                  upcomingTasks.add({
                    'title': a['topic'],
                    'due_date': a['due_date'],
                    'type': 'Activity',
                  });
                }
              }
            }

            upcomingTasks.sort(
              (a, b) => DateTime.parse(
                a['due_date'].toString(),
              ).compareTo(DateTime.parse(b['due_date'].toString())),
            );

            return Scaffold(
              body: Container(
                decoration: BoxDecoration(
                  gradient: AppColors.backgroundGradient,
                ),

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
                                "My Learning",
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
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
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

                            const SizedBox(height: 14),

                            _buildGridOptions(context),

                            const SizedBox(height: 24),

                            const Text(
                              "Recent Activities",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),

                            const SizedBox(height: 12),

                            _buildRecentActivities(recentItems),

                            const SizedBox(height: 24),

                            const Text(
                              "Upcoming Tasks",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),

                            const SizedBox(height: 12),

                            _buildUpcomingTasks(upcomingTasks),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildGridOptions(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.05,

      children: [
        _OptionCard(
          title: "Lessons",
          image: AppImages.studentLessons,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const StudentLessonsListScreen(),
              ),
            );
          },
        ),

        _OptionCard(
          title: "Quizzes",
          image: AppImages.studentQuizzes,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const StudentQuizzesListScreen(),
              ),
            );
          },
        ),

        _OptionCard(
          title: "Activities",
          image: AppImages.studentActivities,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const StudentActivitiesListScreen(),
              ),
            );
          },
        ),

        _OptionCard(
          title: "Attendance",
          image: AppImages.studentAttendance,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const StudentAttendanceScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentActivities(List<Map<String, dynamic>> recentItems) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: Padding(
        padding: const EdgeInsets.all(14),

        child: Column(
          children: [
            if (recentItems.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text("No recent activities"),
              )
            else
              ...recentItems.take(5).map((item) {
                final time = item['time'] is DateTime
                    ? item['time']
                    : DateTime.parse(item['time'].toString());

                return _notificationItem(
                  item['title'],
                  "${item['type']} • ${timeago.format(time.toLocal())}",
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingTasks(List<Map<String, dynamic>> upcomingTasks) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: Padding(
        padding: const EdgeInsets.all(14),

        child: Column(
          children: [
            if (upcomingTasks.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text("No upcoming tasks"),
              )
            else
              ...upcomingTasks.take(5).map((task) {
                return _notificationItem(
                  "${task['type']}: ${task['title']}",
                  getDueText(task['due_date']),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _notificationItem(String text, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),

      child: Row(
        children: [
          const Icon(Icons.notifications, size: 20, color: Colors.blue),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),

                const SizedBox(height: 2),

                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String getDueText(String dueDate) {
    final due = DateTime.parse(dueDate);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    final difference = dueDay.difference(today).inDays;

    if (difference < 0) {
      return "Past Due";
    } else if (difference == 0) {
      return "Due Today";
    } else if (difference == 1) {
      return "Due Tomorrow";
    } else {
      return "Due in $difference days";
    }
  }
}

class _OptionCard extends StatelessWidget {
  final String title;
  final String image;
  final VoidCallback onTap;

  const _OptionCard({
    required this.title,
    required this.image,
    required this.onTap,
  });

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

          children: [
            SizedBox(
              height: 90,
              width: double.infinity,

              child: Image.asset(image, fit: BoxFit.contain),
            ),

            Padding(
              padding: const EdgeInsets.all(10),

              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
