import 'package:flutter/material.dart';
import 'package:q_room/core/constants/app_colors.dart';
import 'package:q_room/data/models/question_model.dart';
import 'package:q_room/pages/dashboard/screens/student/quiz_result_screen.dart';
import 'package:q_room/services/quiz_service.dart';

class TakeQuizScreen extends StatefulWidget {
  final String quizId;
  final String title;
  final List<QuestionModel> questions;

  const TakeQuizScreen({
    super.key,
    required this.quizId,
    required this.title,
    required this.questions,
  });

  @override
  State<TakeQuizScreen> createState() => _TakeQuizScreenState();
}

class _TakeQuizScreenState extends State<TakeQuizScreen> {
  Map<int, String> selectedAnswers = {};

  int currentQuestionIndex = 0;

  void _selectAnswer(int questionIndex, String label) {
    setState(() {
      selectedAnswers[questionIndex] = label;
    });
  }

  void _nextQuestion() {
    if (currentQuestionIndex < widget.questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
      });
    }
  }

  void _previousQuestion() {
    if (currentQuestionIndex > 0) {
      setState(() {
        currentQuestionIndex--;
      });
    }
  }

  Future<void> _submitQuiz() async {
    if (selectedAnswers.length < widget.questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please answer all questions")),
      );

      return;
    }

    final quizService = QuizService();

    try {
      final submissionId = await quizService.submitQuiz(
        quizId: widget.quizId,
        questions: widget.questions,
        answers: selectedAnswers,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => QuizResultScreen(
            quizId: widget.quizId,
            submissionId: submissionId,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error submitting quiz: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),

        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Question ${currentQuestionIndex + 1} of ${widget.questions.length}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              LinearProgressIndicator(
                value: (currentQuestionIndex + 1) / widget.questions.length,
                borderRadius: BorderRadius.circular(20),
                minHeight: 8,
              ),

              const SizedBox(height: 30),

              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Q${currentQuestionIndex + 1}. ${q.question}",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 24),

                      Expanded(
                        child: ListView.builder(
                          itemCount: q.choices.length,
                          itemBuilder: (context, i) {
                            final label = ['A', 'B', 'C', 'D'][i];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color:
                                      selectedAnswers[currentQuestionIndex] ==
                                          label
                                      ? Colors.blue
                                      : Colors.grey.shade300,
                                  width:
                                      selectedAnswers[currentQuestionIndex] ==
                                          label
                                      ? 2
                                      : 1,
                                ),
                              ),

                              child: RadioListTile<String>(
                                value: label,
                                groupValue:
                                    selectedAnswers[currentQuestionIndex],
                                onChanged: (val) {
                                  if (val != null) {
                                    _selectAnswer(currentQuestionIndex, val);
                                  }
                                },
                                title: Text(q.choices[i]),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: currentQuestionIndex == 0
                          ? null
                          : _previousQuestion,

                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text("Previous"),
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: ElevatedButton(
                      onPressed:
                          currentQuestionIndex == widget.questions.length - 1
                          ? _submitQuiz
                          : _nextQuestion,

                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),

                      child: Text(
                        currentQuestionIndex == widget.questions.length - 1
                            ? "Submit Quiz"
                            : "Next",
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
