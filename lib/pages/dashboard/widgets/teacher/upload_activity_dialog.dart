import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import 'package:q_room/services/activity_service.dart';

class UploadActivityDialog extends ConsumerStatefulWidget {
  const UploadActivityDialog({super.key});

  @override
  ConsumerState<UploadActivityDialog> createState() =>
      _UploadActivityDialogState();
}

class _UploadActivityDialogState extends ConsumerState<UploadActivityDialog> {
  final _formKey = GlobalKey<FormState>();

  final topicController = TextEditingController();
  final gradeController = TextEditingController();
  final sectionController = TextEditingController();
  final descriptionController = TextEditingController();
  DateTime? dueDate;

  PlatformFile? pickedFile;
  bool isLoading = false;

  final activityService = ActivityService();

  @override
  void dispose() {
    topicController.dispose();
    gradeController.dispose();
    sectionController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> pickFile() async {
    final result = await FilePicker.pickFiles();

    if (result != null) {
      setState(() {
        pickedFile = result.files.first;
      });
    }
  }

  Future<void> pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        dueDate = picked;
      });
    }
  }

  Future<void> handleUpload() async {
    if (!_formKey.currentState!.validate()) return;

    if (pickedFile == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select a file")));
      return;
    }
    if (dueDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select a due date")));
      return;
    }

    try {
      setState(() => isLoading = true);

      final file = File(pickedFile!.path!);

      await activityService.uploadActivity(
        topic: topicController.text.trim(),
        grade: gradeController.text.trim(),
        section: sectionController.text.trim(),
        description: descriptionController.text.trim(),
        dueDate: dueDate!.toIso8601String(),
        file: file,
        fileName: pickedFile!.name,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Activity uploaded successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Upload failed: $e")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),

      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),

        child: SingleChildScrollView(
          child: Form(
            key: _formKey,

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),

                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),

                    gradient: LinearGradient(
                      colors: [Color(0xFF4A90E2), Color(0xFF357ABD)],
                    ),
                  ),

                  child: const Column(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white24,

                        child: Icon(
                          Icons.assignment_outlined,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),

                      SizedBox(height: 14),

                      Text(
                        "Upload Activity",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 6),

                      Text(
                        "Create assignments and activities",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(24),

                  child: Column(
                    children: [
                      _buildInputField(
                        controller: topicController,
                        label: "Topic",
                        icon: Icons.menu_book_outlined,
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: _buildInputField(
                              controller: gradeController,
                              label: "Grade",
                              icon: Icons.school_outlined,
                            ),
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: _buildInputField(
                              controller: sectionController,
                              label: "Section",
                              icon: Icons.groups_outlined,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: descriptionController,
                        maxLines: 4,

                        validator: (value) => value == null || value.isEmpty
                            ? "Enter description"
                            : null,

                        decoration: InputDecoration(
                          labelText: "Description",

                          alignLabelWithHint: true,

                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(bottom: 70),
                            child: Icon(
                              Icons.description_outlined,
                              color: Color(0xFF4A90E2),
                            ),
                          ),

                          filled: true,
                          fillColor: Colors.grey.shade100,

                          contentPadding: const EdgeInsets.all(18),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),

                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),

                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),

                            borderSide: const BorderSide(
                              color: Color(0xFF4A90E2),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      InkWell(
                        onTap: pickDueDate,
                        borderRadius: BorderRadius.circular(16),

                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),

                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(16),

                            border: Border.all(color: Colors.grey.shade300),
                          ),

                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_month,
                                color: Colors.blue.shade700,
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Text(
                                  dueDate == null
                                      ? "Select Due Date"
                                      : "Due: ${dueDate!.toLocal().toString().split(' ')[0]}",

                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: dueDate == null
                                        ? Colors.grey[700]
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      InkWell(
                        onTap: pickFile,
                        borderRadius: BorderRadius.circular(18),

                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),

                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(18),

                            border: Border.all(color: Colors.grey.shade300),
                          ),

                          child: Column(
                            children: [
                              Icon(
                                Icons.attach_file,
                                size: 38,
                                color: Colors.blue.shade700,
                              ),

                              const SizedBox(height: 10),

                              Text(
                                pickedFile == null
                                    ? "Tap to Upload File"
                                    : pickedFile!.name,

                                textAlign: TextAlign.center,

                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: pickedFile == null
                                      ? Colors.grey[700]
                                      : Colors.black87,
                                ),
                              ),

                              if (pickedFile == null) ...[
                                const SizedBox(height: 6),

                                Text(
                                  "PDF, DOCX, PPT, Images, etc.",
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        height: 54,

                        child: ElevatedButton.icon(
                          onPressed: isLoading ? null : handleUpload,

                          icon: isLoading
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.cloud_upload),

                          label: Text(
                            isLoading ? "Uploading..." : "Upload Activity",

                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4A90E2),
                            foregroundColor: Colors.white,
                            elevation: 0,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () => Navigator.pop(context),

                        child: Text(
                          "Cancel",
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,

      validator: (value) =>
          value == null || value.isEmpty ? "Required field" : null,

      decoration: InputDecoration(
        labelText: label,

        prefixIcon: Icon(icon, color: const Color(0xFF4A90E2)),

        filled: true,
        fillColor: Colors.grey.shade100,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),

          borderSide: const BorderSide(color: Color(0xFF4A90E2), width: 1.5),
        ),
      ),
    );
  }
}
