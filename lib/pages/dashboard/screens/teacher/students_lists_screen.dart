import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_room/providers/students_provider.dart';
import 'package:q_room/data/models/student_params.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:q_room/data/models/profile_model.dart';
import 'package:gal/gal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:q_room/core/constants/app_colors.dart';

class StudentsListsScreen extends ConsumerStatefulWidget {
  final String grade;
  final String section;

  const StudentsListsScreen({
    super.key,
    required this.grade,
    required this.section,
  });

  @override
  ConsumerState<StudentsListsScreen> createState() =>
      _StudentsListsScreenState();
}

class _StudentsListsScreenState extends ConsumerState<StudentsListsScreen> {
  final screenshotController = ScreenshotController();

  final TextEditingController searchController = TextEditingController();

  int _visibleCount = 10;

  String searchQuery = "";

  String _getInitials(String name) {
    final parts = name.trim().split(' ');

    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }

    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  void _showQr(BuildContext context, Profile student) {
    final qrData = student.id;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text("${student.name} QR"),

          content: Screenshot(
            controller: screenshotController,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 10),

                  QrImageView(data: qrData, size: 200),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () async {
                final image = await screenshotController.capture();

                if (image == null) return;

                await Gal.putImageBytes(image);

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("QR saved!")));
              },
              child: const Text("Download"),
            ),

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    final studentsAsync = ref.watch(
      studentsProvider(
        StudentParams(
          grade: widget.grade,
          section: widget.section,
          studentId: user!.id,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("My Students"),
        centerTitle: true,
        foregroundColor: Colors.black,
        elevation: 0,

        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        "Grade ${widget.grade}",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        "Section ${widget.section}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 15),
                      ),
                    ],
                  ),
                ),

                Container(
                  width: 170,
                  height: 45,

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .05),
                        blurRadius: 6,
                      ),
                    ],
                  ),

                  child: TextField(
                    controller: searchController,

                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },

                    decoration: const InputDecoration(
                      hintText: "Search",
                      prefixIcon: Icon(Icons.search),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Expanded(
              child: studentsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),

                error: (e, _) => Center(child: Text("Error: $e")),

                data: (students) {
                  if (students.isEmpty) {
                    return const Center(child: Text("No students yet"));
                  }

                  students.sort(
                    (a, b) =>
                        a.name.toLowerCase().compareTo(b.name.toLowerCase()),
                  );

                  final filteredStudents = students.where((student) {
                    return student.name.toLowerCase().contains(
                      searchQuery.toLowerCase(),
                    );
                  }).toList();

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: _visibleCount > filteredStudents.length
                              ? filteredStudents.length
                              : _visibleCount,

                          itemBuilder: (context, index) {
                            return _buildStudentCard(
                              context,
                              filteredStudents[index],
                            );
                          },
                        ),
                      ),

                      if (filteredStudents.length > 10)
                        Align(
                          alignment: Alignment.centerRight,

                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                if (_visibleCount >= filteredStudents.length) {
                                  _visibleCount = 10;
                                } else {
                                  _visibleCount += 10;

                                  if (_visibleCount > filteredStudents.length) {
                                    _visibleCount = filteredStudents.length;
                                  }
                                }
                              });
                            },

                            child: Text(
                              _visibleCount >= filteredStudents.length
                                  ? "Show Less"
                                  : "Show More",
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentCard(BuildContext context, Profile student) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .05), blurRadius: 8),
        ],
      ),

      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.blue,

            backgroundImage:
                student.avatarUrl != null && student.avatarUrl!.isNotEmpty
                ? NetworkImage(student.avatarUrl!)
                : null,

            child: student.avatarUrl == null || student.avatarUrl!.isEmpty
                ? Text(
                    _getInitials(student.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Text(
              student.name,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => _showQr(context, student),

                child: _buildActionButton("QR", Colors.green),
              ),

              const SizedBox(width: 8),

              _buildActionButton("Delete", Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),

      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(10),
      ),

      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
