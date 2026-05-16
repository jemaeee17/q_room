import 'package:flutter/material.dart';
import 'package:q_room/services/lesson_service.dart';
import 'package:q_room/core/constants/app_colors.dart';
import 'package:q_room/core/constants/app_images.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';

class LessonDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> lesson;

  const LessonDetailsScreen({super.key, required this.lesson});

  @override
  State<LessonDetailsScreen> createState() => _LessonDetailsScreenState();
}

class _LessonDetailsScreenState extends State<LessonDetailsScreen> {
  Map<String, dynamic>? lessonData;
  final LessonService lessonService = LessonService();

  final TextEditingController topicController = TextEditingController();

  final TextEditingController gradeController = TextEditingController();

  final TextEditingController sectionController = TextEditingController();

  bool isSaving = false;

  File? selectedFile;
  String? selectedFileName;

  @override
  void initState() {
    super.initState();

    fetchLesson();
  }

  Future<void> fetchLesson() async {
    final lesson = await lessonService.getLessonById(widget.lesson['id']);

    if (lesson != null) {
      lessonData = lesson;

      topicController.text = lesson['topic'] ?? '';

      gradeController.text = lesson['grade'] ?? '';

      sectionController.text = lesson['section'] ?? '';

      setState(() {});
    }
  }

  Future<void> updateLesson() async {
    setState(() {
      isSaving = true;
    });

    try {
      String? uploadedFileUrl = lessonData?['file_url'];

      if (selectedFile != null) {
        final fileBytes = await selectedFile!.readAsBytes();

        final filePath =
            'lessons/${DateTime.now().millisecondsSinceEpoch}_$selectedFileName';

        await lessonService.supabase.storage
            .from('lessons')
            .uploadBinary(filePath, fileBytes);

        uploadedFileUrl = lessonService.supabase.storage
            .from('lessons')
            .getPublicUrl(filePath);
      }

      await lessonService.updateLesson(
        lessonId: widget.lesson['id'],
        topic: topicController.text.trim(),
        grade: gradeController.text.trim(),
        section: sectionController.text.trim(),
        fileUrl: uploadedFileUrl,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lesson updated successfully')),
        );

        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }

    setState(() {
      isSaving = false;
    });
  }

  Future<void> deleteLesson() async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Lesson'),
        content: const Text('Are you sure you want to delete this lesson?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),

          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await lessonService.deleteLesson(widget.lesson['id']);

      if (mounted) {
        Navigator.pop(context, true);

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Lesson deleted')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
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
    final fileUrl = lessonData?['file_url'] ?? '';
    final fileName = fileUrl.toString().split('/').last;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        backgroundColor: AppColors.secondaryBackgroundColor,
        elevation: 0,

        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),

        title: const Text(
          'Lesson Details',
          style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black),
        ),

        actions: [
          IconButton(
            onPressed: deleteLesson,
            icon: const Icon(Icons.delete, color: Colors.red),
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            SizedBox(
              height: 180,
              child: Image.asset(AppImages.studentLessons, fit: BoxFit.contain),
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
                          'Lesson Information',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      TextField(
                        controller: topicController,

                        decoration: InputDecoration(
                          labelText: 'Topic',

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
                          labelText: 'Grade',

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
                          labelText: 'Section',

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
                        'Attached File',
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
                              color: AppColors.buttons,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                selectedFileName ?? fileName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            TextButton.icon(
                              onPressed: pickFile,
                              icon: const Icon(Icons.upload_file),
                              label: const Text('Replace'),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 35),

                      SizedBox(
                        width: double.infinity,
                        height: 55,

                        child: ElevatedButton(
                          onPressed: isSaving ? null : updateLesson,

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
                                  'Save Changes',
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
      ),
    );
  }
}
