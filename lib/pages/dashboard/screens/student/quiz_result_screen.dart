import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:q_room/core/constants/app_colors.dart';

class QuizResultScreen extends StatefulWidget {
  final String quizId;
  final String submissionId;

  const QuizResultScreen({
    super.key,
    required this.quizId,
    required this.submissionId,
  });

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  final supabase = Supabase.instance.client;

  int score = 0;
  int total = 0;

  bool isLoading = true;

  List<Map<String, dynamic>> answers = [];

  @override
  void initState() {
    super.initState();
    loadResult();
  }

  Future<void> loadResult() async {
    try {
      final submission = await supabase
          .from('quiz_submissions')
          .select()
          .eq('id', widget.submissionId)
          .single();

      final answersRes = await supabase
          .from('student_answers')
          .select('''
            *,
            questions(question_text, correct_choice_id),
            choices(id, text, label)
          ''')
          .eq('submission_id', widget.submissionId);

      if (!mounted) return;

      setState(() {
        score = submission['score'] ?? 0;
        total = submission['total'] ?? 0;

        answers = List<Map<String, dynamic>>.from(answersRes);

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to load result: $e")));
    }
  }

  Future<String> getCorrectAnswerText(
    String questionId,
    String correctChoiceId,
  ) async {
    final res = await supabase
        .from('choices')
        .select('text')
        .eq('id', correctChoiceId)
        .single();

    return res['text'];
  }

  double get percentage {
    if (total == 0) return 0;

    return (score / total) * 100;
  }

  Color get scoreColor {
    if (percentage >= 75) {
      return Colors.green;
    } else if (percentage >= 50) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.backgroundGradient),

        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),

                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),

                    const SizedBox(width: 8),

                    const Text(
                      "Quiz Result",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),

                  child: Column(
                    children: [
                      const SizedBox(height: 30),

                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              scoreColor.withValues(alpha: .8),
                              scoreColor,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: scoreColor.withValues(alpha: .35),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),

                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "$score/$total",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              "${percentage.toStringAsFixed(0)}%",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      Text(
                        percentage >= 75
                            ? "Excellent Work!"
                            : percentage >= 50
                            ? "Good Job!"
                            : "Keep Practicing!",

                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "You completed the quiz successfully",
                        style: TextStyle(color: Colors.grey.shade600),
                      ),

                      const SizedBox(height: 30),

                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: answers.length,
                          itemBuilder: (context, index) {
                            final a = answers[index];
                            final questionText =
                                a['questions']['question_text'];
                            final correctChoiceId =
                                a['questions']['correct_choice_id'];
                            final userAnswerText = a['choices']['text'];
                            final isCorrect = a['is_correct'];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: .04),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),

                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isCorrect
                                              ? Colors.green.withValues(
                                                  alpha: .15,
                                                )
                                              : Colors.red.withValues(
                                                  alpha: .15,
                                                ),
                                        ),

                                        child: Icon(
                                          isCorrect ? Icons.check : Icons.close,
                                          color: isCorrect
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                      ),

                                      const SizedBox(width: 12),

                                      Expanded(
                                        child: Text(
                                          "Q${index + 1}. $questionText",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 18),

                                  Text(
                                    "Your Answer",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    userAnswerText,
                                    style: TextStyle(
                                      color: isCorrect
                                          ? Colors.green
                                          : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  if (!isCorrect)
                                    FutureBuilder<String>(
                                      future: getCorrectAnswerText(
                                        a['question_id'],
                                        correctChoiceId,
                                      ),
                                      builder: (context, snapshot) {
                                        if (!snapshot.hasData) {
                                          return const SizedBox();
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            top: 14,
                                          ),

                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "Correct Answer",
                                                style: TextStyle(
                                                  color: Colors.grey.shade600,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),

                                              const SizedBox(height: 4),

                                              Text(
                                                snapshot.data!,
                                                style: const TextStyle(
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
