import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:q_room/providers/students_provider.dart';
import 'package:q_room/providers/class_provider.dart';

class AddStudentDialog extends ConsumerStatefulWidget {
  const AddStudentDialog({super.key});

  @override
  ConsumerState<AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends ConsumerState<AddStudentDialog> {
  final emailController = TextEditingController();
  final nameController = TextEditingController();
  final gradeController = TextEditingController();
  final sectionController = TextEditingController();

  final supabase = Supabase.instance.client;

  @override
  void dispose() {
    emailController.dispose();
    nameController.dispose();
    gradeController.dispose();
    sectionController.dispose();
    super.dispose();
  }

  Future<void> _addStudent() async {
    final email = emailController.text.trim();
    final name = nameController.text.trim();
    final grade = gradeController.text.trim();
    final section = sectionController.text.trim();

    if (email.isEmpty || name.isEmpty || grade.isEmpty || section.isEmpty) {
      _showMessage("Please fill all fields");
      return;
    }

    final user = supabase.auth.currentUser;

    if (user == null) {
      _showMessage("User not logged in");
      return;
    }

    try {
      final student = await supabase
          .from('profiles')
          .select()
          .eq('email', email)
          .eq('role', 'student')
          .maybeSingle();

      if (student == null) {
        _showMessage("Student not found. Ask them to register first.");
        return;
      }

      if (student['name'] != name ||
          student['grade_level'] != grade ||
          student['section'] != section) {
        _showMessage("Student info does not match.");
        return;
      }

      final studentId = student['id'];

      final existingLink = await supabase
          .from('teacher_students')
          .select()
          .eq('teacher_id', user.id)
          .eq('student_id', studentId)
          .maybeSingle();

      if (existingLink != null) {
        _showMessage("Student already added");
        return;
      }

      await supabase.from('teacher_students').insert({
        'teacher_id': user.id,
        'student_id': studentId,
      });

      ref.invalidate(studentsProvider);
      ref.invalidate(classesProvider);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _showMessage("Error: $e");
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),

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
                        Icons.person_add_alt_1,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),

                    SizedBox(height: 14),

                    Text(
                      "Add Student",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 6),

                    Text(
                      "Connect a student to your class",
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
                      controller: emailController,
                      label: "Student Email",
                      icon: Icons.email_outlined,
                    ),

                    const SizedBox(height: 16),

                    _buildInputField(
                      controller: nameController,
                      label: "Student Name",
                      icon: Icons.person_outline,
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

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      height: 54,

                      child: ElevatedButton.icon(
                        onPressed: _addStudent,

                        icon: const Icon(Icons.add),

                        label: const Text(
                          "Add Student",
                          style: TextStyle(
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
                      onPressed: () => Navigator.pop(context),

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
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,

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
