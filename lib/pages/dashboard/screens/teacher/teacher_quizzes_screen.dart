import 'package:flutter/material.dart';
import 'package:q_room/services/quiz_service.dart';
import 'package:q_room/pages/dashboard/screens/teacher/preview_quiz_screen.dart';
import 'package:q_room/core/constants/app_colors.dart';

class TeacherQuizzesScreen extends StatefulWidget {
  const TeacherQuizzesScreen({super.key});

  @override
  State<TeacherQuizzesScreen> createState() => _TeacherQuizzesScreenState();
}

class _TeacherQuizzesScreenState extends State<TeacherQuizzesScreen> {
  final QuizService quizService = QuizService();

  late Future<List<Map<String, dynamic>>> quizzesFuture;

  @override
  void initState() {
    super.initState();
    quizzesFuture = quizService.getTeacherQuizzesRaw();
  }

  Future<void> _openQuiz(Map<String, dynamic> quiz) async {
    try {
      final questions = await quizService.getQuizQuestions(quiz['id']);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PreviewQuizScreen(
            quizId: quiz['id'],
            title: quiz['title'],
            subject: quiz['subject'],
            grade: quiz['grade'],
            section: quiz['section'],
            dueDate: quiz['due_date'] != null
                ? DateTime.parse(quiz['due_date'])
                : null,
            questions: questions,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to load quiz: $e")));
    }
  }

  Widget _buildQuizItem(Map<String, dynamic> quiz) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text(
          quiz['title'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "${quiz['subject']} • Grade ${quiz['grade']} • Section ${quiz['section']}\n"
          "Due: ${quiz['due_date'] != null ? quiz['due_date'].toString().split('T')[0] : 'No due date'}",
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => _openQuiz(quiz),
        ),

        onTap: () => _openQuiz(quiz),
      ),
    );
  }

  Widget _buildBody() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: quizzesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }

        final quizzes = snapshot.data ?? [];

        if (quizzes.isEmpty) {
          return const Center(child: Text("No quizzes yet"));
        }

        return ListView.builder(
          itemCount: quizzes.length,
          itemBuilder: (context, index) {
            return _buildQuizItem(quizzes[index]);
          },
        );
      },
    );
  }

  Future<void> _refresh() async {
    setState(() {
      quizzesFuture = quizService.getTeacherQuizzesRaw();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Quizzes"),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),
      body: RefreshIndicator(onRefresh: _refresh, child: _buildBody()),
    );
  }
}
