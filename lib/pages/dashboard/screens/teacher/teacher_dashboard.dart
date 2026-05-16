import 'package:flutter/material.dart';
import 'package:q_room/pages/dashboard/widgets/teacher/teacher_top_bar.dart';
import 'package:q_room/pages/dashboard/widgets/teacher/teacher_gradient_card.dart';
import 'package:q_room/pages/dashboard/widgets/teacher/stats_card.dart';
import 'package:q_room/pages/dashboard/widgets/teacher/action_button.dart';
import 'package:q_room/pages/dashboard/widgets/teacher/add_student_dialog.dart';
import 'package:q_room/pages/dashboard/widgets/teacher/upload_lesson_dialog.dart';
import 'package:q_room/pages/dashboard/screens/teacher/qr_scanner_screen.dart';
import 'package:q_room/pages/dashboard/widgets/teacher/upload_activity_dialog.dart';
import 'package:q_room/services/attendance_service.dart';
import 'package:q_room/routes/app_routes.dart';
import 'package:q_room/core/constants/app_colors.dart';
import 'package:q_room/core/constants/app_images.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/services.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => TeacherDashboardState();
}

class TeacherDashboardState extends State<TeacherDashboard> {
  final supabase = Supabase.instance.client;
  final AttendanceService attendanceService = AttendanceService();

  int studentCount = 0;
  int lessonCount = 0;
  int activityCount = 0;
  int quizCount = 0;

  String? teacherName;
  String? avatarUrl;

  @override
  void initState() {
    super.initState();
    fetchTeacherProfile();
    fetchStudentCount();
    fetchLessonCount();
    fetchActivityCount();
    fetchQuizCount();
  }

  Future<void> fetchTeacherProfile() async {
    final user = supabase.auth.currentUser;

    if (user != null) {
      final data = await supabase
          .from('profiles')
          .select('name, avatar_url')
          .eq('id', user.id)
          .single();

      setState(() {
        teacherName = data['name'];
        avatarUrl =
            "${data['avatar_url']}?t=${DateTime.now().millisecondsSinceEpoch}";
      });
    }
  }

  Future<void> fetchStudentCount() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final response = await supabase
          .from('teacher_students')
          .select('student_id')
          .eq('teacher_id', user.id);

      setState(() {
        studentCount = response.length;
      });
    } catch (e) {
      debugPrint('Error fetching student count: $e');
    }
  }

  Future<void> fetchLessonCount() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final response = await supabase
          .from('lessons')
          .select('id')
          .eq('teacher_id', user.id);

      setState(() {
        lessonCount = response.length;
      });
    } catch (e) {
      debugPrint('Error fetching lesson count: $e');
    }
  }

  Future<void> fetchActivityCount() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final response = await supabase
          .from('activities')
          .select('id')
          .eq('teacher_id', user.id);

      setState(() {
        activityCount = response.length;
      });
    } catch (e) {
      debugPrint('Error fetching activity count: $e');
    }
  }

  Future<void> fetchQuizCount() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final response = await supabase
          .from('quizzes')
          .select('id')
          .eq('teacher_id', user.id);

      setState(() {
        quizCount = response.length;
      });
    } catch (e) {
      debugPrint('Error fetching quiz count: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,

        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QRScannerScreen()),
            );

            if (result != null) {
              print("SCANNED QR: $result");
              final message = await attendanceService.saveAttendance(result);
              print("ATTENDANCE RESULT: $message");

              if (!mounted) return;

              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(message)));
            }
          },
          child: const Icon(Icons.qr_code_scanner),
        ),

        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TeacherTopBar(
                      teacherName: teacherName,
                      avatarUrl: avatarUrl,
                    ),

                    const SizedBox(height: 20),

                    const TeacherGradientCard(),

                    const SizedBox(height: 20),

                    const Text(
                      "Quick Actions",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 14),

                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.15,
                      children: [
                        ActionButton(
                          imagePath: AppImages.addStudent,
                          height: 80,
                          label: "Add Student",
                          onTap: () async {
                            final result = await showDialog(
                              context: context,
                              builder: (_) => const AddStudentDialog(),
                            );

                            if (result == true) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Student added successfully"),
                                ),
                              );
                            }
                          },
                        ),

                        ActionButton(
                          imagePath: AppImages.studentQuizzes,
                          height: 80,
                          label: "Create Quiz",
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.createQuizScreen,
                            );
                          },
                        ),

                        ActionButton(
                          imagePath: AppImages.studentLessons,
                          height: 80,
                          label: "Upload Lesson",
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => const UploadLessonDialog(),
                            );
                          },
                        ),

                        ActionButton(
                          imagePath: AppImages.studentActivities,
                          height: 80,
                          label: "Upload Activities",
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => const UploadActivityDialog(),
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    StatsCard(
                      studentCount: studentCount,
                      lessonCount: lessonCount,
                      activityCount: activityCount,
                      quizCount: quizCount,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
