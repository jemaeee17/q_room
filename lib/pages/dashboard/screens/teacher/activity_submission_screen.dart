import 'package:flutter/material.dart';
import 'package:q_room/services/activity_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:q_room/core/constants/app_colors.dart';
import 'package:q_room/core/constants/app_images.dart';

class ActivitySubmissionScreen extends StatefulWidget {
  final Map<String, dynamic> submission;

  const ActivitySubmissionScreen({super.key, required this.submission});

  @override
  State<ActivitySubmissionScreen> createState() =>
      _ActivitySubmissionScreenState();
}

class _ActivitySubmissionScreenState extends State<ActivitySubmissionScreen> {
  final _formKey = GlobalKey<FormState>();

  final controller = TextEditingController();

  bool isSaving = false;

  String getFileName(String url) {
    return url.split('/').last.split('?').first;
  }

  Future<void> openFile(String url) async {
    final uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  Future<void> saveGrade() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      setState(() {
        isSaving = true;
      });

      final input = controller.text.trim();

      await ActivityService().gradeSubmission(widget.submission['id'], input);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Grade saved successfully")));

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }

    if (mounted) {
      setState(() {
        isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.submission['answer_text'];

    final fileUrl = widget.submission['file_url'];

    final fileName = widget.submission['file_name'];

    final grade = widget.submission['grade'];

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("Student Submission"),

        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),

            SizedBox(
              height: 180,
              child: Image.asset(
                AppImages.studentActivities,
                fit: BoxFit.contain,
              ),
            ),

            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),

                decoration: const BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(35),
                    topRight: Radius.circular(35),
                  ),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 15,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),

                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Center(
                          child: Text(
                            "Submission Details",

                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        const Text(
                          "Answer",

                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),

                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(16),
                          ),

                          child: Text(
                            content ?? "No answer submitted",

                            style: const TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ),

                        if (fileUrl != null) ...[
                          const SizedBox(height: 25),

                          const Text(
                            "Attached File",

                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          GestureDetector(
                            onTap: () => openFile(fileUrl),

                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),

                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(16),
                              ),

                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.insert_drive_file,
                                    color: Colors.blue,
                                  ),

                                  const SizedBox(width: 10),

                                  Expanded(
                                    child: Text(
                                      fileName ?? getFileName(fileUrl),

                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Colors.blue,
                                      ),

                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),

                                  const Icon(Icons.open_in_new),
                                ],
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 30),

                        if (grade == null) ...[
                          TextFormField(
                            controller: controller,
                            keyboardType: TextInputType.text,

                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Please enter a grade";
                              }

                              final input = value.trim();

                              if (!input.contains('/')) {
                                return "Use format like 10/10";
                              }

                              final parts = input.split('/');

                              if (parts.length != 2) {
                                return "Invalid format";
                              }

                              final score = int.tryParse(parts[0]);

                              final total = int.tryParse(parts[1]);

                              if (score == null || total == null) {
                                return "Enter valid numbers";
                              }

                              if (total <= 0) {
                                return "Total must be greater than 0";
                              }

                              if (score < 0 || score > total) {
                                return "Invalid score";
                              }

                              return null;
                            },

                            decoration: InputDecoration(
                              labelText: "Enter Grade (e.g. 10/10)",

                              filled: true,
                              fillColor: Colors.grey.shade100,

                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),

                              prefixIcon: const Icon(Icons.grade),
                            ),
                          ),

                          const SizedBox(height: 25),

                          SizedBox(
                            width: double.infinity,
                            height: 55,

                            child: ElevatedButton(
                              onPressed: isSaving ? null : saveGrade,

                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.buttons,
                                elevation: 0,

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50),
                                ),
                              ),

                              child: isSaving
                                  ? const CircularProgressIndicator(
                                      color: AppColors.primaryColor,
                                    )
                                  : const Text(
                                      "Save Grade",

                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                            ),
                          ),
                        ] else ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),

                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(18),
                            ),

                            child: Row(
                              children: [
                                const Icon(Icons.grade, color: Colors.green),

                                const SizedBox(width: 10),

                                Text(
                                  "Grade: $grade",

                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
