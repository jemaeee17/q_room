import 'package:flutter/material.dart';
import 'package:q_room/services/activity_log_service.dart';
import 'package:q_room/data/models/activity_log_model.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:q_room/pages/dashboard/screens/teacher/activity_students_screen.dart';
import 'package:q_room/pages/dashboard/screens/teacher/lesson_details_screen.dart';
import 'package:q_room/core/constants/app_colors.dart';

class TeacherContentScreen extends StatefulWidget {
  final String type;

  const TeacherContentScreen({super.key, required this.type});

  @override
  State<TeacherContentScreen> createState() => _TeacherContentScreenState();
}

class _TeacherContentScreenState extends State<TeacherContentScreen> {
  final service = ActivityLogService();
  late Future<List<ActivityLog>> future;

  @override
  void initState() {
    super.initState();
    future = service.getLogsByType(widget.type);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.type == 'lesson' ? "My Lessons" : "My Activities";

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),
      body: FutureBuilder<List<ActivityLog>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(child: Text("No data found"));
          }

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final item = data[index];
              print("REFERENCE ID: ${item.referenceId}");
              final timeAgo = timeago.format(item.createdAt);

              return ListTile(
                leading: Icon(
                  widget.type == 'lesson' ? Icons.menu_book : Icons.assignment,
                  color: Colors.blue,
                ),
                title: Text(item.title),
                subtitle: Text("Grade ${item.grade} - Section ${item.section}"),
                trailing: Text(timeAgo, style: const TextStyle(fontSize: 12)),
                onTap: () async {
                  if (widget.type == 'lesson') {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LessonDetailsScreen(
                          lesson: {
                            'id': item.referenceId,
                            'topic': item.title,
                            'grade': item.grade,
                            'section': item.section,
                          },
                        ),
                      ),
                    );

                    setState(() {
                      future = service.getLogsByType(widget.type);
                    });
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ActivityStudentsScreen(
                          activityId: item.referenceId,
                          title: item.title,
                        ),
                      ),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
