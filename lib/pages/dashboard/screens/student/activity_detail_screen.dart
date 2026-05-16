import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'package:q_room/services/activity_submission_service.dart';
import 'package:q_room/pages/dashboard/screens/student/activity_submission_view_screen.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_room/providers/student_dashboard_provider.dart';
import 'package:q_room/data/models/student_params.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:q_room/core/constants/app_colors.dart';

class ActivityDetailScreen extends StatefulWidget {
  final Map<String, dynamic> activity;

  final WidgetRef ref;

  const ActivityDetailScreen({
    super.key,
    required this.activity,
    required this.ref,
  });

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  final TextEditingController answerController = TextEditingController();

  File? selectedFile;

  bool isSubmitting = false;

  String getFileName(String url) {
    return Uri.parse(url).pathSegments.last;
  }

  Future<void> openFile(String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No file available")));

      return;
    }

    final uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Could not open file")));
    }
  }

  Future<void> pickFile() async {
    final result = await FilePicker.pickFiles();

    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Selected: ${result.files.single.name}")),
      );
    }
  }

  Future<void> submitAnswer() async {
    if (isSubmitting) return;

    if (isOverdue()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Submission is closed")));

      return;
    }

    final text = answerController.text;

    if (text.isEmpty && selectedFile == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please provide an answer")));

      return;
    }

    setState(() => isSubmitting = true);

    final service = ActivitySubmissionService();

    try {
      final submission = await service.submitActivity(
        activityId: widget.activity['id'],

        answerText: text,

        file: selectedFile,
      );

      if (!mounted) return;

      widget.ref.invalidate(
        studentDashboardProvider(
          StudentParams(
            grade: widget.activity['grade'],

            section: widget.activity['section'],

            studentId: Supabase.instance.client.auth.currentUser!.id,
          ),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ActivitySubmissionViewScreen(submission: submission),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Submission failed: $e")));
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  bool isOverdue() {
    final dueDateStr = widget.activity['due_date'];

    if (dueDateStr == null) {
      return false;
    }

    final dueDate = DateTime.parse(dueDateStr);

    return dueDate.isBefore(DateTime.now());
  }

  @override
  void dispose() {
    answerController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;

    final fileUrl = activity['file_url'] ?? '';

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
                      "Activity Details",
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

                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(22),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const SizedBox(height: 6),

                        Container(
                          width: double.infinity,

                          padding: const EdgeInsets.all(22),

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius: BorderRadius.circular(28),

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
                              Row(
                                children: [
                                  Container(
                                    width: 60,

                                    height: 60,

                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),

                                      color: Colors.orange.withValues(
                                        alpha: 0.12,
                                      ),
                                    ),

                                    child: const Icon(
                                      Icons.assignment,

                                      color: Colors.orange,

                                      size: 32,
                                    ),
                                  ),

                                  const SizedBox(width: 16),

                                  Expanded(
                                    child: Text(
                                      activity['topic'] ?? 'No title',

                                      style: const TextStyle(
                                        fontSize: 24,

                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              Text(
                                activity['description'] ?? 'No description',

                                style: TextStyle(
                                  fontSize: 15,

                                  height: 1.6,

                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        if (activity['due_date'] != null)
                          Container(
                            width: double.infinity,

                            padding: const EdgeInsets.all(18),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius: BorderRadius.circular(22),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),

                                  blurRadius: 8,

                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),

                            child: Row(
                              children: [
                                Container(
                                  width: 52,

                                  height: 52,

                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),

                                    color: isOverdue()
                                        ? Colors.red.withValues(alpha: 0.12)
                                        : Colors.blue.withValues(alpha: 0.12),
                                  ),

                                  child: Icon(
                                    isOverdue()
                                        ? Icons.timer_off
                                        : Icons.schedule,

                                    color: isOverdue()
                                        ? Colors.red
                                        : Colors.blue,
                                  ),
                                ),

                                const SizedBox(width: 16),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      Text(
                                        isOverdue()
                                            ? "Submission Closed"
                                            : "Due Date",

                                        style: TextStyle(
                                          color: Colors.grey.shade600,

                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),

                                      const SizedBox(height: 4),

                                      Text(
                                        activity['due_date'].toString().split(
                                          'T',
                                        )[0],

                                        style: TextStyle(
                                          fontSize: 16,

                                          fontWeight: FontWeight.bold,

                                          color: isOverdue()
                                              ? Colors.red
                                              : Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                        if (fileUrl.isNotEmpty) ...[
                          const SizedBox(height: 20),

                          Container(
                            width: double.infinity,

                            padding: const EdgeInsets.all(20),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius: BorderRadius.circular(24),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),

                                  blurRadius: 8,

                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                const Text(
                                  "Attached File",

                                  style: TextStyle(
                                    fontSize: 18,

                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 16),

                                InkWell(
                                  onTap: () => openFile(fileUrl),

                                  borderRadius: BorderRadius.circular(18),

                                  child: Container(
                                    padding: const EdgeInsets.all(16),

                                    decoration: BoxDecoration(
                                      color: Colors.blue.withValues(
                                        alpha: 0.08,
                                      ),

                                      borderRadius: BorderRadius.circular(18),
                                    ),

                                    child: Row(
                                      children: [
                                        Container(
                                          width: 52,

                                          height: 52,

                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),

                                            color: Colors.blue.withValues(
                                              alpha: 0.15,
                                            ),
                                          ),

                                          child: const Icon(
                                            Icons.attach_file,

                                            color: Colors.blue,
                                          ),
                                        ),

                                        const SizedBox(width: 16),

                                        Expanded(
                                          child: Text(
                                            getFileName(fileUrl),

                                            overflow: TextOverflow.ellipsis,

                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,

                                              color: Colors.blue,
                                            ),
                                          ),
                                        ),

                                        const Icon(
                                          Icons.open_in_new,

                                          color: Colors.blue,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),

                        const Text(
                          "Your Answer",

                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: answerController,

                          maxLines: 6,

                          decoration: InputDecoration(
                            hintText: "Type your answer here...",

                            filled: true,

                            fillColor: Colors.white,

                            contentPadding: const EdgeInsets.all(18),

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),

                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        SizedBox(
                          width: double.infinity,

                          child: OutlinedButton.icon(
                            onPressed: pickFile,
                            icon: const Icon(Icons.upload_file),
                            label: const Text("Upload File"),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),
                        ),

                        if (selectedFile != null) ...[
                          const SizedBox(height: 16),

                          Container(
                            padding: const EdgeInsets.all(16),

                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.08),

                              borderRadius: BorderRadius.circular(18),
                            ),

                            child: Row(
                              children: [
                                const Icon(
                                  Icons.insert_drive_file,

                                  color: Colors.green,
                                ),

                                const SizedBox(width: 10),

                                Expanded(
                                  child: Text(
                                    selectedFile!.path.split('/').last,

                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),

                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      selectedFile = null;
                                    });
                                  },

                                  icon: const Icon(
                                    Icons.close,

                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 32),

                        SizedBox(
                          width: double.infinity,

                          height: 58,

                          child: ElevatedButton(
                            onPressed: isOverdue() || isSubmitting
                                ? null
                                : submitAnswer,

                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),

                            child: isSubmitting
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : Text(
                                    isOverdue()
                                        ? "Submission Closed"
                                        : "Submit Activity",

                                    style: const TextStyle(
                                      fontSize: 16,

                                      fontWeight: FontWeight.bold,

                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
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
