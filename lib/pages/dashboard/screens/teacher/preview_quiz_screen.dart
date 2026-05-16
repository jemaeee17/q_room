import 'package:flutter/material.dart';
import 'package:q_room/data/models/question_model.dart';
import 'package:q_room/services/quiz_service.dart';
import 'package:q_room/routes/app_routes.dart';
import 'package:q_room/core/constants/app_colors.dart';

class PreviewQuizScreen extends StatefulWidget {
  final String? quizId;
  final String title;
  final String subject;
  final String grade;
  final String section;
  final DateTime? dueDate;
  final List<QuestionModel> questions;

  const PreviewQuizScreen({
    super.key,
    this.quizId,
    required this.title,
    required this.subject,
    required this.grade,
    required this.section,
    required this.dueDate,
    required this.questions,
  });

  @override
  State<PreviewQuizScreen> createState() => _PreviewQuizScreenState();
}

class _PreviewQuizScreenState extends State<PreviewQuizScreen> {
  final QuizService quizService = QuizService();

  List<QuestionModel> questions = [];
  List<TextEditingController> questionControllers = [];
  List<List<TextEditingController>> choiceControllers = [];
  List<String> correctAnswers = [];

  List<Map<String, dynamic>> submissions = [];
  bool isLoadingStudents = true;

  int? editingIndex;

  int currentQuestionIndex = 0;
  int _visibleStudentsCount = 10;

  DateTime? editableDueDate;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    editableDueDate = widget.dueDate;

    questions = List.from(widget.questions);

    for (var q in questions) {
      questionControllers.add(TextEditingController(text: q.question));

      choiceControllers.add(
        q.choices.map((c) => TextEditingController(text: c)).toList(),
      );

      correctAnswers.add(q.correctLabel);
    }
    fetchSubmissions();
  }

  String _formatDate(DateTime date) {
    return "${date.month}/${date.day}/${date.year}";
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');

    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }

    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _addQuestionInline() {
    if (editingIndex != null) {
      _showSnack("Finish editing current question first");
      return;
    }

    setState(() {
      questions.add(
        QuestionModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          question: "",
          choices: ["", "", "", ""],
          correctLabel: "A",
        ),
      );

      questionControllers.add(TextEditingController());
      choiceControllers.add(List.generate(4, (_) => TextEditingController()));
      correctAnswers.add("A");

      editingIndex = questions.length - 1;
    });
  }

  Future<void> saveFinalQuiz() async {
    for (int i = 0; i < questionControllers.length; i++) {
      if (questionControllers[i].text.trim().isEmpty ||
          choiceControllers[i].any((c) => c.text.trim().isEmpty)) {
        _showSnack("Please complete all questions before saving");
        return;
      }
    }

    for (int i = 0; i < questions.length; i++) {
      questions[i] = QuestionModel(
        id: questions[i].id,
        question: questionControllers[i].text.trim(),
        choices: choiceControllers[i].map((c) => c.text.trim()).toList(),
        correctLabel: correctAnswers[i],
      );
    }

    try {
      setState(() {
        isSaving = true;
      });

      if (widget.quizId == null) {
        await quizService.saveQuiz(
          title: widget.title,
          subject: widget.subject,
          grade: widget.grade,
          section: widget.section,
          questions: questions,
          dueDate: editableDueDate,
        );
      } else {
        await quizService.updateQuiz(
          quizId: widget.quizId!,
          title: widget.title,
          subject: widget.subject,
          grade: widget.grade,
          section: widget.section,
          questions: questions,
          dueDate: editableDueDate,
        );
      }

      _showSnack("Quiz saved successfully!");

      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }

      Navigator.pushReplacementNamed(
        context,
        AppRoutes.teacherNavigationScreen,
      );
    } catch (e) {
      _showSnack("Error: $e");
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Future<void> fetchSubmissions() async {
    if (widget.quizId == null) {
      setState(() => isLoadingStudents = false);
      return;
    }
    try {
      final data = await quizService.getQuizStudents(widget.quizId!);

      if (!mounted) return;

      setState(() {
        submissions = data;
        isLoadingStudents = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoadingStudents = false);
      _showSnack("Error loading students: $e");
    }
  }

  @override
  void dispose() {
    for (var c in questionControllers) {
      c.dispose();
    }
    for (var list in choiceControllers) {
      for (var c in list) {
        c.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: widget.quizId == null ? 1 : 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Preview Quiz"),
          flexibleSpace: Container(
            decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
          ),
          bottom: TabBar(
            tabs: widget.quizId == null
                ? [Tab(text: "Questions")]
                : [Tab(text: "Questions"), Tab(text: "Students")],
          ),
        ),
        body: TabBarView(
          children: widget.quizId == null
              ? [_buildQuestionsTab()]
              : [_buildQuestionsTab(), _buildStudentsTab()],
        ),
      ),
    );
  }

  Widget _buildQuestionsTab() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(5),
          child: Row(
            children: [
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  editableDueDate != null
                      ? "Due: ${_formatDate(editableDueDate!)}"
                      : "No due date",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ),

              IconButton(
                icon: const Icon(Icons.edit, color: Colors.red),
                onPressed: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: editableDueDate ?? DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );

                  if (pickedDate != null) {
                    setState(() {
                      editableDueDate = pickedDate;
                    });
                  }
                },
              ),
            ],
          ),
        ),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: editingIndex == currentQuestionIndex
                      ? _buildEditView(
                          questions[currentQuestionIndex],
                          currentQuestionIndex,
                        )
                      : _buildDisplayView(
                          questions[currentQuestionIndex],
                          currentQuestionIndex,
                        ),
                ),
              ),
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: currentQuestionIndex > 0
                    ? () {
                        setState(() {
                          currentQuestionIndex--;
                        });
                      }
                    : null,
                child: const Text("Previous"),
              ),

              Text(
                "Question ${currentQuestionIndex + 1} of ${questions.length}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              ElevatedButton(
                onPressed: currentQuestionIndex < questions.length - 1
                    ? () {
                        setState(() {
                          currentQuestionIndex++;
                        });
                      }
                    : null,
                child: const Text("Next"),
              ),
            ],
          ),
        ),

        _buildBottomButtons(),
      ],
    );
  }

  Widget _buildBottomButtons() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add),
              onPressed: _addQuestionInline,
              label: const Text("Add Question"),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isSaving ? null : saveFinalQuiz,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttons,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              child: isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryColor,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [SizedBox(width: 8), Text("Save Quiz")],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentsTab() {
    if (isLoadingStudents) {
      return const Center(child: CircularProgressIndicator());
    }

    if (submissions.isEmpty) {
      return const Center(child: Text("No students found"));
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),

            itemCount: _visibleStudentsCount > submissions.length
                ? submissions.length
                : _visibleStudentsCount,

            itemBuilder: (context, index) {
              final s = submissions[index];

              final studentName = s['name'] ?? 'Unknown';
              final score = s['score'];
              final hasAnswered = score != null;

              String formattedDate = "Not submitted";

              if (s['submitted_at'] != null) {
                final date = DateTime.parse(s['submitted_at']);

                formattedDate =
                    "${date.month}/${date.day}/${date.year} "
                    "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 12),

                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue,

                    backgroundImage:
                        s['avatar_url'] != null &&
                            s['avatar_url'].toString().isNotEmpty
                        ? NetworkImage(s['avatar_url'])
                        : null,

                    child:
                        s['avatar_url'] == null ||
                            s['avatar_url'].toString().isEmpty
                        ? Text(
                            _getInitials(studentName),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),

                  title: Text(studentName),

                  subtitle: Text(
                    hasAnswered
                        ? "Submitted: $formattedDate"
                        : "Not answered yet",
                  ),

                  trailing: hasAnswered
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              "Score",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),

                            Text(
                              "$score",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          "Not Answered",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              );
            },
          ),
        ),

        if (submissions.length > 10)
          Align(
            alignment: Alignment.centerRight,

            child: Padding(
              padding: const EdgeInsets.only(right: 16, bottom: 8),

              child: TextButton(
                onPressed: () {
                  setState(() {
                    if (_visibleStudentsCount >= submissions.length) {
                      _visibleStudentsCount = 10;
                    } else {
                      _visibleStudentsCount += 10;

                      if (_visibleStudentsCount > submissions.length) {
                        _visibleStudentsCount = submissions.length;
                      }
                    }
                  });
                },

                child: Text(
                  _visibleStudentsCount >= submissions.length
                      ? "Show Less"
                      : "Show More",
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDisplayView(QuestionModel q, int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Q${index + 1}. ${q.question}",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 10),

        ...List.generate(4, (i) {
          final label = ['A', 'B', 'C', 'D'][i];

          return Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: q.correctLabel == label ? Colors.green.shade50 : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "$label. ${q.choices[i]}",
              style: TextStyle(
                fontWeight: q.correctLabel == label
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          );
        }),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  editingIndex = index;
                });
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEditView(QuestionModel q, int index) {
    final questionController = questionControllers[index];
    final choices = choiceControllers[index];

    return Column(
      children: [
        TextField(
          controller: questionController,
          decoration: const InputDecoration(labelText: "Question"),
        ),

        const SizedBox(height: 10),

        ...List.generate(4, (i) {
          return TextField(
            controller: choices[i],
            decoration: InputDecoration(
              labelText: "Choice ${['A', 'B', 'C', 'D'][i]}",
            ),
          );
        }),

        const SizedBox(height: 10),

        DropdownButtonFormField<String>(
          initialValue: correctAnswers[index],
          items: [
            'A',
            'B',
            'C',
            'D',
          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (val) {
            if (val != null) {
              setState(() {
                correctAnswers[index] = val;
              });
            }
          },
        ),

        const SizedBox(height: 10),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () {
                setState(() {
                  editingIndex = null;
                });
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  questions[index] = QuestionModel(
                    id: questions[index].id,
                    question: questionController.text.trim(),
                    choices: choices.map((c) => c.text.trim()).toList(),
                    correctLabel: correctAnswers[index],
                  );

                  editingIndex = null;
                });
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ],
    );
  }
}
