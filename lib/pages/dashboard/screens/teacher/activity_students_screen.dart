import 'package:flutter/material.dart';
import 'package:q_room/services/activity_service.dart';
import 'package:q_room/pages/dashboard/screens/teacher/activity_submission_screen.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:q_room/core/constants/app_colors.dart';
import 'package:q_room/core/constants/app_images.dart';

class ActivityStudentsScreen extends StatefulWidget {
  final String activityId;
  final String title;

  const ActivityStudentsScreen({
    super.key,
    required this.activityId,
    required this.title,
  });

  @override
  State<ActivityStudentsScreen> createState() => _ActivityStudentsScreenState();
}

class _ActivityStudentsScreenState extends State<ActivityStudentsScreen> {
  final ActivityService activityService = ActivityService();
  List<Map<String, dynamic>> students = [];
  Map<String, dynamic>? activityData;

  int visibleStudents = 10;

  bool isLoadingStudents = true;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController gradeController = TextEditingController();
  final TextEditingController sectionController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  final TextEditingController maxSubmissionController = TextEditingController();

  bool isSaving = false;

  File? selectedFile;
  String? selectedFileName;

  @override
  void initState() {
    super.initState();

    fetchStudents();
    fetchActivityDetails();
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');

    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }

    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Future<void> fetchStudents() async {
    try {
      final data = await activityService.getActivityStudents(widget.activityId);

      if (!mounted) return;

      setState(() {
        students = data;
        isLoadingStudents = false;
      });
    } catch (e) {
      setState(() {
        isLoadingStudents = false;
      });
    }
  }

  Future<void> fetchActivityDetails() async {
    final activity = await activityService.getActivityById(widget.activityId);

    if (activity == null) return;
    activityData = activity;

    titleController.text = activity['topic'] ?? '';

    descriptionController.text = activity['description'] ?? '';

    gradeController.text = activity['grade'] ?? '';

    sectionController.text = activity['section'] ?? '';

    dueDateController.text = activity['due_date'] != null
        ? activity['due_date'].toString().split('T')[0]
        : '';

    maxSubmissionController.text =
        activity['max_submissions']?.toString() ?? '1';

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> updateActivity() async {
    try {
      setState(() {
        isSaving = true;
      });

      String? uploadedFileUrl;

      final currentActivity = await activityService.getActivityById(
        widget.activityId,
      );

      uploadedFileUrl = currentActivity?['file_url'];

      if (selectedFile != null) {
        final bytes = await selectedFile!.readAsBytes();

        final path =
            "activities/${DateTime.now().millisecondsSinceEpoch}_$selectedFileName";

        await activityService.supabase.storage
            .from('activities')
            .uploadBinary(path, bytes);

        uploadedFileUrl = activityService.supabase.storage
            .from('activities')
            .getPublicUrl(path);
      }

      await activityService.updateActivity(
        activityId: widget.activityId,
        title: titleController.text.trim(),
        instructions: descriptionController.text.trim(),
        fileUrl: uploadedFileUrl,
        grade: gradeController.text.trim(),
        section: sectionController.text.trim(),
        dueDate: dueDateController.text.trim(),
        maxSubmissions: int.tryParse(maxSubmissionController.text.trim()) ?? 1,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Activity updated successfully")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }

    setState(() {
      isSaving = false;
    });
  }

  Future<void> pickFile() async {
    final result = await FilePicker.pickFiles();

    if (result != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);

        selectedFileName = result.files.single.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,

      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),

          flexibleSpace: Container(
            decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
          ),

          bottom: const TabBar(
            tabs: [
              Tab(text: "Details"),
              Tab(text: "Students"),
            ],
          ),
        ),

        body: TabBarView(children: [_buildDetailsTab(), _buildStudentsTab()]),
      ),
    );
  }

  Widget _buildDetailsTab() {
    final fileUrl = activityData?['file_url'] ?? '';

    final currentFileName = fileUrl.toString().split('/').last;

    return Container(
      color: Colors.grey[100],

      child: Column(
        children: [
          const SizedBox(height: 10),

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Center(
                      child: Text(
                        "Activity Details",

                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    TextField(
                      controller: titleController,

                      decoration: InputDecoration(
                        labelText: "Title",

                        filled: true,
                        fillColor: Colors.grey.shade100,

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    TextField(
                      controller: descriptionController,
                      maxLines: 5,

                      decoration: InputDecoration(
                        labelText: "Description",

                        filled: true,
                        fillColor: Colors.grey.shade100,

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    TextField(
                      controller: gradeController,

                      decoration: InputDecoration(
                        labelText: "Grade",

                        filled: true,
                        fillColor: Colors.grey.shade100,

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    TextField(
                      controller: sectionController,

                      decoration: InputDecoration(
                        labelText: "Section",

                        filled: true,
                        fillColor: Colors.grey.shade100,

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    TextField(
                      controller: dueDateController,
                      readOnly: true,

                      decoration: InputDecoration(
                        labelText: "Due Date",

                        filled: true,
                        fillColor: Colors.grey.shade100,

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),

                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_month),

                          onPressed: () async {
                            final pickedDate = await showDatePicker(
                              context: context,

                              initialDate: DateTime.now(),

                              firstDate: DateTime.now(),

                              lastDate: DateTime(2100),
                            );

                            if (pickedDate != null) {
                              dueDateController.text = pickedDate
                                  .toIso8601String()
                                  .split('T')[0];

                              setState(() {});
                            }
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    TextField(
                      controller: maxSubmissionController,
                      keyboardType: TextInputType.number,

                      decoration: InputDecoration(
                        labelText: "Max Submissions",

                        filled: true,
                        fillColor: Colors.grey.shade100,

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      "Attached File",

                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Container(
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
                              selectedFileName ?? currentFileName,

                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                          TextButton.icon(
                            onPressed: pickFile,

                            icon: const Icon(Icons.upload_file),

                            label: const Text("Replace"),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 35),

                    SizedBox(
                      width: double.infinity,
                      height: 55,

                      child: ElevatedButton(
                        onPressed: isSaving ? null : updateActivity,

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
                                "Save Changes",

                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryText,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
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

    if (students.isEmpty) {
      return const Center(child: Text("No students found"));
    }

    return Padding(
      padding: const EdgeInsets.all(16),

      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: visibleStudents > students.length
                  ? students.length
                  : visibleStudents,

              itemBuilder: (context, index) {
                final s = students[index];

                final name = s['name'] ?? 'Unknown';

                final avatarUrl = s['avatar_url'];

                final submission = s['submission'];

                final hasSubmitted = submission != null;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                      ),
                    ],
                  ),

                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,

                        backgroundColor: Colors.blue,

                        backgroundImage:
                            avatarUrl != null && avatarUrl.toString().isNotEmpty
                            ? NetworkImage(avatarUrl)
                            : null,

                        child: avatarUrl == null || avatarUrl.toString().isEmpty
                            ? Text(
                                _getInitials(name),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              name,

                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              hasSubmitted ? "Submitted" : "Not submitted",

                              style: TextStyle(
                                color: hasSubmitted ? Colors.green : Colors.red,

                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (hasSubmitted)
                        TextButton(
                          onPressed: () async {
                            await Navigator.push(
                              context,

                              MaterialPageRoute(
                                builder: (_) => ActivitySubmissionScreen(
                                  submission: submission,
                                ),
                              ),
                            );

                            fetchStudents();
                          },

                          child: const Text("Open"),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),

          if (students.length > 10)
            Align(
              alignment: Alignment.centerRight,

              child: TextButton(
                onPressed: () {
                  setState(() {
                    if (visibleStudents >= students.length) {
                      visibleStudents = 10;
                    } else {
                      visibleStudents += 10;

                      if (visibleStudents > students.length) {
                        visibleStudents = students.length;
                      }
                    }
                  });
                },

                child: Text(
                  visibleStudents >= students.length
                      ? "Show Less"
                      : "Show More",
                ),
              ),
            ),
        ],
      ),
    );
  }
}
