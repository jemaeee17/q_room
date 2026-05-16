import 'package:flutter/material.dart';
import 'package:q_room/services/lesson_service.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:q_room/core/constants/app_colors.dart';

class StudentLessonsListScreen extends StatefulWidget {
  const StudentLessonsListScreen({super.key});

  @override
  State<StudentLessonsListScreen> createState() =>
      _StudentLessonsListScreenState();
}

class _StudentLessonsListScreenState extends State<StudentLessonsListScreen> {
  final lessonService = LessonService();

  List<Map<String, dynamic>> lessons = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLessons();
  }

  Future<void> fetchLessons() async {
    try {
      final data = await lessonService.getStudentLessons();

      if (!mounted) return;

      setState(() {
        lessons = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading lessons: $e")));
    }
  }

  String getFileName(String url, int index) {
    if (url.isEmpty) return "lesson_${index + 1}.pdf";

    try {
      final uri = Uri.parse(url);

      if (uri.pathSegments.isNotEmpty) {
        String name = uri.pathSegments.last;

        name = name.split('?').first;

        if (!name.contains('.')) {
          name += '.pdf';
        }

        return name;
      }
    } catch (_) {}

    return "lesson_${index + 1}.pdf";
  }

  Future<void> downloadFile(String url, String fileName) async {
    try {
      final dir = await getExternalStorageDirectory();

      if (dir == null) throw Exception("Storage not available");

      final filePath = "${dir.path}/$fileName";

      await Dio().download(url, filePath);

      await OpenFilex.open(filePath);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Saved: $fileName")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Download failed: $e")));
    }
  }

  Future<void> openFile(String url) async {
    if (url.isEmpty) return;

    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Cannot open file")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lessons"),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),
      backgroundColor: Colors.grey[100],
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : lessons.isEmpty
          ? const Center(child: Text("No lessons available"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: lessons.length,
              itemBuilder: (context, index) {
                final lesson = lessons[index];

                final fileUrl = lesson['file_url'] ?? '';
                final fileName = getFileName(fileUrl, index);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.menu_book, color: Colors.blue),
                    title: Text(lesson['topic'] ?? 'No title'),
                    subtitle: Text(
                      "Grade ${lesson['grade'] ?? '-'} • Section ${lesson['section'] ?? '-'}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: fileUrl.isEmpty
                              ? null
                              : () => downloadFile(fileUrl, fileName),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                    onTap: () => openFile(fileUrl),
                  ),
                );
              },
            ),
    );
  }
}
