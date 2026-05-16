import 'package:flutter/material.dart';
import 'package:q_room/pages/dashboard/screens/student/student_dashboard.dart';
import 'package:q_room/pages/dashboard/screens/student/student_lessons.dart';
import 'package:q_room/pages/dashboard/screens/student/student_profile.dart';
import 'package:q_room/core/constants/app_colors.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  int _selectedIndex = 0;

  final GlobalKey<StudentDashboardState> dashboardKey =
      GlobalKey<StudentDashboardState>();

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [
      StudentDashboard(key: dashboardKey),
      const StudentLessons(),
      const StudentProfile(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 0) {
      dashboardKey.currentState?.fetchProfile();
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
