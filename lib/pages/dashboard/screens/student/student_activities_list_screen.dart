import 'package:flutter/material.dart';
import 'package:q_room/services/activity_service.dart';
import 'package:q_room/pages/dashboard/screens/student/activity_detail_screen.dart';
import 'package:q_room/services/activity_submission_service.dart';
import 'package:q_room/pages/dashboard/screens/student/activity_submission_view_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_room/core/constants/app_colors.dart';

class StudentActivitiesListScreen extends ConsumerStatefulWidget {
  const StudentActivitiesListScreen({super.key});

  @override
  ConsumerState<StudentActivitiesListScreen> createState() =>
      _StudentActivitiesListScreenState();
}

class _StudentActivitiesListScreenState
    extends ConsumerState<StudentActivitiesListScreen> {
  final activityService = ActivityService();

  List<Map<String, dynamic>> activities = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchActivities();
  }

  Future<void> fetchActivities() async {
    try {
      final data = await activityService.getStudentActivities();

      if (!mounted) return;

      setState(() {
        activities = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading activities: $e")));
    }
  }

  Future<void> openActivity(Map<String, dynamic> activity) async {
    final submissionService = ActivitySubmissionService();

    try {
      final submission = await submissionService.getMySubmission(
        activity['id'],
      );

      final dueDate = activity['due_date'] != null
          ? DateTime.parse(activity['due_date'])
          : null;

      final isExpired = dueDate != null && dueDate.isBefore(DateTime.now());

      if (isExpired && submission == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("This activity is already past due.")),
        );
        return;
      }

      if (!mounted) return;

      if (submission != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ActivitySubmissionViewScreen(submission: submission),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ActivityDetailScreen(activity: activity, ref: ref),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Activities"),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
        ),
      ),
      backgroundColor: Colors.grey[100],
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : activities.isEmpty
          ? const Center(child: Text("No activities available"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: activities.length,
              itemBuilder: (context, index) {
                final activity = activities[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.assignment, color: Colors.orange),
                    title: Text(activity['topic'] ?? 'Untitled Activity'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Grade ${activity['grade']} • Section ${activity['section']}",
                        ),

                        if (activity['due_date'] != null)
                          Builder(
                            builder: (_) {
                              final dueDate = DateTime.parse(
                                activity['due_date'],
                              );
                              final isExpired = dueDate.isBefore(
                                DateTime.now(),
                              );

                              final isSubmitted = activity['submitted'] == true;

                              return Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Due: ${dueDate.month}/${dueDate.day}/${dueDate.year}",
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isExpired
                                            ? Colors.red
                                            : Colors.grey,
                                      ),
                                    ),
                                  ),

                                  if (isSubmitted) ...[
                                    const SizedBox(width: 8),

                                    const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                      size: 16,
                                    ),

                                    const SizedBox(width: 4),

                                    const Flexible(
                                      child: Text(
                                        "Submitted",
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],

                                  if (isExpired && !isSubmitted) ...[
                                    const SizedBox(width: 6),

                                    const Flexible(
                                      child: Text(
                                        "Past Due",
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => openActivity(activity),
                  ),
                );
              },
            ),
    );
  }
}
