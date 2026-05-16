import 'package:flutter/material.dart';
import 'package:q_room/core/constants/app_colors.dart';
import 'package:q_room/pages/dashboard/screens/teacher/teacher_dashboard.dart';
import 'package:q_room/pages/dashboard/screens/teacher/teacher_classes.dart';
import 'package:q_room/pages/dashboard/screens/teacher/teacher_lessons.dart';
import 'package:q_room/pages/dashboard/screens/teacher/teacher_profile.dart';

class TeacherNavigationScreen extends StatefulWidget {
  const TeacherNavigationScreen({super.key});

  @override
  State<TeacherNavigationScreen> createState() =>
      _TeacherNavigationScreenState();
}

class _TeacherNavigationScreenState extends State<TeacherNavigationScreen> {
  int _selectedIndex = 0;

  final GlobalKey<TeacherDashboardState> dashboardKey =
      GlobalKey<TeacherDashboardState>();

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [
      TeacherDashboard(key: dashboardKey),
      const TeacherClasses(),
      const TeacherLessons(),
      const TeacherProfile(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 0) {
      dashboardKey.currentState?.fetchTeacherProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.primaryText,
          selectedItemColor: AppColors.secondaryText,
          unselectedItemColor: Colors.grey,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.school), label: "Classes"),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book),
              label: "Lessons",
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          ],
        ),
      ),
    );
  }
}
