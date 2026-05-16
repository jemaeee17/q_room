import 'package:flutter/material.dart';
import 'package:q_room/data/models/question_model.dart';
import 'package:q_room/pages/dashboard/screens/teacher/preview_quiz_screen.dart';
import 'package:q_room/core/constants/app_colors.dart';

class CreateQuizScreen extends StatefulWidget {
  const CreateQuizScreen({super.key});

  @override
  State<CreateQuizScreen> createState() => _CreateQuizScreenState();
}

class _CreateQuizScreenState extends State<CreateQuizScreen> {
  final titleController = TextEditingController();
  final subjectController = TextEditingController();
  final gradeController = TextEditingController();
  final sectionController = TextEditingController();
  final dueDateController = TextEditingController();
  DateTime? selectedDueDate;

  final questionController = TextEditingController();
  final choiceAController = TextEditingController();
  final choiceBController = TextEditingController();
  final choiceCController = TextEditingController();
  final choiceDController = TextEditingController();
  final correctAnswerController = TextEditingController();

  List<QuestionModel> questions = [];

  void addQuestion() {
    final q = questionController.text.trim();
    final a = choiceAController.text.trim();
    final b = choiceBController.text.trim();
    final c = choiceCController.text.trim();
    final d = choiceDController.text.trim();
    final correct = correctAnswerController.text.trim().toUpperCase();

    if (q.isEmpty || a.isEmpty || b.isEmpty || c.isEmpty || d.isEmpty) {
      _showSnack("Fill all fields");
      return;
    }

    if (!['A', 'B', 'C', 'D'].contains(correct)) {
      _showSnack("Correct answer must be A, B, C, or D");
      return;
    }

    setState(() {
      questions.add(
        QuestionModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          question: q,
          choices: [a, b, c, d],
          correctLabel: correct,
        ),
      );
    });

    _clearQuestionFields();
  }

  Future<void> _pickDueDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDueDate = picked;
        dueDateController.text = "${picked.year}-${picked.month}-${picked.day}";
      });
    }
  }

  Future<void> goToPreview() async {
    final q = questionController.text.trim();
    final a = choiceAController.text.trim();
    final b = choiceBController.text.trim();
    final c = choiceCController.text.trim();
    final d = choiceDController.text.trim();
    final correct = correctAnswerController.text.trim().toUpperCase();

    bool isValidLast =
        q.isNotEmpty &&
        a.isNotEmpty &&
        b.isNotEmpty &&
        c.isNotEmpty &&
        d.isNotEmpty &&
        ['A', 'B', 'C', 'D'].contains(correct);

    bool isDuplicate = questions.any(
      (question) =>
          question.question == q &&
          question.choices.join() == [a, b, c, d].join(),
    );

    if (isValidLast && !isDuplicate) {
      questions.add(
        QuestionModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          question: q,
          choices: [a, b, c, d],
          correctLabel: correct,
        ),
      );
    }

    if (titleController.text.trim().isEmpty ||
        subjectController.text.trim().isEmpty ||
        gradeController.text.trim().isEmpty ||
        sectionController.text.trim().isEmpty ||
        selectedDueDate == null) {
      _showSnack("Fill all quiz details");
      return;
    }

    if (questions.isEmpty) {
      _showSnack("Add at least one question");
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewQuizScreen(
          title: titleController.text.trim(),
          subject: subjectController.text.trim(),
          grade: gradeController.text.trim(),
          section: sectionController.text.trim(),
          dueDate: selectedDueDate,
          questions: questions,
        ),
      ),
    );

    if (result == true) {
      setState(() {
        questions.clear();
      });

      _clearAllFields();

      _showSnack("Quiz saved successfully!");
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _clearQuestionFields() {
    questionController.clear();
    choiceAController.clear();
    choiceBController.clear();
    choiceCController.clear();
    choiceDController.clear();
    correctAnswerController.clear();
  }

  void _clearAllFields() {
    titleController.clear();
    subjectController.clear();
    gradeController.clear();
    sectionController.clear();
    dueDateController.clear();
    selectedDueDate = null;
    _clearQuestionFields();
  }

  @override
  void dispose() {
    titleController.dispose();
    subjectController.dispose();
    gradeController.dispose();
    sectionController.dispose();
    questionController.dispose();
    choiceAController.dispose();
    choiceBController.dispose();
    choiceCController.dispose();
    choiceDController.dispose();
    correctAnswerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Create Quiz",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        elevation: 0,

        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            _buildQuizDetailsCard(),

            const SizedBox(height: 20),

            _buildQuestionCard(),

            const SizedBox(height: 20),

            _buildActionButtons(),

            const SizedBox(height: 25),

            if (questions.isNotEmpty) ...[
              const Text(
                "Added Questions",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              _buildQuestionsList(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuizDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .05), blurRadius: 10),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Row(
            children: [
              Icon(Icons.quiz, color: Colors.blue),

              SizedBox(width: 8),

              Text(
                "Quiz Details",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),

          const SizedBox(height: 20),

          _buildTextField("Quiz Title", titleController),

          const SizedBox(height: 14),

          _buildTextField("Subject", subjectController),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(child: _buildTextField("Grade", gradeController)),

              const SizedBox(width: 12),

              Expanded(child: _buildTextField("Section", sectionController)),
            ],
          ),

          const SizedBox(height: 14),

          TextField(
            controller: dueDateController,
            readOnly: true,
            onTap: _pickDueDate,

            decoration: InputDecoration(
              labelText: "Due Date",

              prefixIcon: const Icon(Icons.calendar_month),

              filled: true,
              fillColor: Colors.grey.shade100,

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,

      decoration: InputDecoration(
        labelText: label,

        filled: true,
        fillColor: Colors.grey.shade100,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: const BorderSide(color: Colors.blue, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildQuestionCard() {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .05), blurRadius: 10),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Row(
            children: [
              Icon(Icons.help_outline, color: Colors.orange),

              SizedBox(width: 8),

              Text(
                "Question",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),

          const SizedBox(height: 20),

          _buildTextField("Enter Question", questionController),

          const SizedBox(height: 14),

          _buildTextField("Choice A", choiceAController),

          const SizedBox(height: 12),

          _buildTextField("Choice B", choiceBController),

          const SizedBox(height: 12),

          _buildTextField("Choice C", choiceCController),

          const SizedBox(height: 12),

          _buildTextField("Choice D", choiceDController),

          const SizedBox(height: 12),

          _buildTextField("Correct Answer (A-D)", correctAnswerController),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: addQuestion,

            icon: const Icon(Icons.add),

            label: const Text("Add Question"),

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: ElevatedButton.icon(
            onPressed: goToPreview,

            icon: const Icon(Icons.arrow_forward),

            label: const Text("Next"),

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: questions.length,

      itemBuilder: (context, index) {
        final q = questions[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .05),
                blurRadius: 8,
              ),
            ],
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                "Question ${index + 1}",
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                q.question,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,

                children: ["A", "B", "C", "D"].asMap().entries.map((entry) {
                  final i = entry.key;
                  final label = entry.value;

                  final isCorrect = q.correctLabel == label;

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),

                    decoration: BoxDecoration(
                      color: isCorrect
                          ? Colors.green.withValues(alpha: .1)
                          : Colors.grey.shade100,

                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: Text(
                      "$label. ${q.choices[i]}",
                      style: TextStyle(
                        color: isCorrect ? Colors.green : Colors.black87,

                        fontWeight: isCorrect
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}
