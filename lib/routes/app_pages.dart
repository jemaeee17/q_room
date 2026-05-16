import 'package:flutter/material.dart';
import 'package:q_room/pages/auth/screens/login_screen.dart';
import 'package:q_room/pages/onboarding/screens/onboarding_screen.dart';
import 'package:q_room/pages/onboarding/screens/role_selector_screen.dart';
import 'package:q_room/pages/auth/screens/teacher_register_screen.dart';
import 'package:q_room/pages/auth/screens/student_register_screen.dart';
import 'package:q_room/pages/dashboard/screens/student/student_dashboard.dart';
import 'package:q_room/presentation/navigation_screen.dart';
import 'package:q_room/pages/dashboard/screens/teacher/teacher_dashboard.dart';
import 'package:q_room/presentation/teacher_navigation_screen.dart';
import 'package:q_room/pages/dashboard/screens/teacher/create_quiz_screen.dart';
import 'package:q_room/pages/dashboard/screens/teacher/students_lists_screen.dart';

class AppPages {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/onboarding':
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case '/roleSelector':
        return MaterialPageRoute(builder: (_) => const RoleSelectorScreen());
      case '/teacherRegisterScreen':
        return MaterialPageRoute(builder: (_) => const TeacherRegisterScreen());
      case '/studentRegisterScreen':
        return MaterialPageRoute(builder: (_) => const StudentRegisterScreen());
      case '/studentDashboard':
        return MaterialPageRoute(builder: (_) => const StudentDashboard());
      case '/navigationScreen':
        return MaterialPageRoute(builder: (_) => const NavigationScreen());
      case '/teacherDashboard':
        return MaterialPageRoute(builder: (_) => const TeacherDashboard());
      case '/teacherNavigationScreen':
        return MaterialPageRoute(
          builder: (_) => const TeacherNavigationScreen(),
        );
      case '/createQuizScreen':
        return MaterialPageRoute(builder: (_) => const CreateQuizScreen());
      case '/studentsListsScreen':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => StudentsListsScreen(
            grade: args['grade'],
            section: args['section'],
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text("No route found"))),
        );
    }
  }
}
