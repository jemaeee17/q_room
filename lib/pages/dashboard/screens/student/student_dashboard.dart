import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:q_room/core/constants/app_colors.dart';
import 'package:q_room/pages/dashboard/widgets/student/dashboard_gradient_card.dart';
import 'package:q_room/pages/dashboard/widgets/student/dashboard_top_bar.dart';
import 'package:q_room/pages/dashboard/widgets/student/student_statistics_card.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => StudentDashboardState();
}

class StudentDashboardState extends State<StudentDashboard> {
  Map<String, dynamic>? profile;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;

      final data = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user!.id)
          .single();

      setState(() {
        profile = data;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching profile: $e');

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (profile == null) {
      return const Scaffold(
        body: Center(child: Text('Failed to load profile')),
      );
    }

    final name = profile!['name'] ?? 'Student';
    final avatarUrl = profile!['avatar_url'];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),

      child: Scaffold(
        backgroundColor: Colors.transparent,

        body: Container(
          width: double.infinity,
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
                    DashboardTopBar(
                      studentName: name,
                      avatarUrl: avatarUrl,
                      onNotificationTap: () {},
                    ),

                    const SizedBox(height: 24),

                    const DashboardGradientCard(),

                    const SizedBox(height: 30),

                    const StudentStatisticsCard(),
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
