import 'package:flutter/material.dart';
import 'package:q_room/services/quiz_service.dart';
import 'package:q_room/pages/dashboard/screens/student/take_quiz_screen.dart';
import 'package:q_room/pages/dashboard/screens/student/quiz_result_screen.dart';
import 'package:q_room/core/constants/app_colors.dart';

class StudentQuizzesListScreen extends StatefulWidget {
  const StudentQuizzesListScreen({super.key});

  @override
  State<StudentQuizzesListScreen> createState() =>
      _StudentQuizzesListScreenState();
}

class _StudentQuizzesListScreenState extends State<StudentQuizzesListScreen> {
  final quizService = QuizService();

  List<Map<String, dynamic>> quizzes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchQuizzes();
  }

  Future<void> fetchQuizzes() async {
    try {
      final data = await quizService.getStudentQuizzes();

      if (!mounted) return;

      setState(() {
        quizzes = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading quizzes: $e")));
    }
  }

  Future<void> _openQuiz(Map<String, dynamic> quiz) async {
    try {
      final submission = await quizService.getSubmission(quiz['id']);

      final dueDate = quiz['due_date'] != null
          ? DateTime.parse(quiz['due_date'])
          : null;

      final isExpired = dueDate != null && dueDate.isBefore(DateTime.now());

      if (isExpired && submission == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("This quiz is already past due.")),
        );
        return;
      }

      if (submission != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QuizResultScreen(
              quizId: quiz['id'],
              submissionId: submission['id'],
            ),
          ),
        );
        return;
      }

      final questions = await quizService.getQuizQuestions(quiz['id']);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TakeQuizScreen(
            quizId: quiz['id'],
            title: quiz['title'],
            questions: questions,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to open quiz: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Quizzes"),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),
      backgroundColor: Colors.grey[100],
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : quizzes.isEmpty
          ? const Center(child: Text("No quizzes available"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: quizzes.length,
              itemBuilder: (context, index) {
                final quiz = quizzes[index];
                final isSubmitted = quiz['submitted'] == true;

                final dueDate = quiz['due_date'] != null
                    ? DateTime.parse(quiz['due_date'])
                    : null;

                final isExpired =
                    dueDate != null && dueDate.isBefore(DateTime.now());

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.quiz, color: Colors.purple),
                    title: Text(quiz['title'] ?? 'Untitled Quiz'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Grade ${quiz['grade']} • Section ${quiz['section']}",
                        ),

                        if (dueDate != null)
                          Row(
                            children: [
                              Text(
                                "Due: ${dueDate.month}/${dueDate.day}/${dueDate.year}",
                                style: TextStyle(
                                  color: isExpired ? Colors.red : Colors.grey,
                                ),
                              ),

                              if (isSubmitted) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  "Submitted",
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],

                              if (isExpired && !isSubmitted)
                                const Text(
                                  " • Quiz is past due",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),

                    onTap: () => _openQuiz(quiz),
                  ),
                );
              },
            ),
    );
  }
}
