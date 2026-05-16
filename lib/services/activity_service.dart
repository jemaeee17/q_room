import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class ActivityService {
  final supabase = Supabase.instance.client;

  Future<void> uploadActivity({
    required String topic,
    required String grade,
    required String section,
    required String description,
    required String dueDate,
    required File file,
    required String fileName,
  }) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    final bytes = await file.readAsBytes();

    final path =
        "${user.id}/${DateTime.now().millisecondsSinceEpoch}_$fileName";

    await supabase.storage
        .from('activities')
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );

    final fileUrl = supabase.storage.from('activities').getPublicUrl(path);

    final activityRes = await supabase
        .from('activities')
        .insert({
          'topic': topic,
          'description': description,
          'due_date': dueDate,
          'file_url': fileUrl,
          'grade': grade,
          'section': section,
          'teacher_id': user.id,
        })
        .select('id')
        .single();

    final activityId = activityRes['id'];

    await supabase.from('activity_logs').insert({
      'type': 'activity',
      'title': topic,
      'teacher_id': user.id,
      'reference_id': activityId,
      'grade': grade,
      'section': section,
    });
  }

  Future<List<Map<String, dynamic>>> getStudentActivities() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    final profile = await supabase
        .from('profiles')
        .select('grade_level, section')
        .eq('id', user.id)
        .single();

    final grade = profile['grade_level'];
    final section = profile['section'];

    final teacherLinks = await supabase
        .from('teacher_students')
        .select('teacher_id')
        .eq('student_id', user.id);

    final teacherIds = List<String>.from(
      teacherLinks.map((e) => e['teacher_id']),
    );

    if (teacherIds.isEmpty) return [];

    final activities = await supabase
        .from('activities')
        .select()
        .eq('grade', grade)
        .eq('section', section)
        .inFilter('teacher_id', teacherIds)
        .order('created_at', ascending: false);

    List<Map<String, dynamic>> result = [];

    for (var activity in activities) {
      final submission = await supabase
          .from('activity_submissions')
          .select('id')
          .eq('activity_id', activity['id'])
          .eq('student_id', user.id)
          .maybeSingle();

      result.add({...activity, 'submitted': submission != null});
    }

    return result;
  }

  Future<List<Map<String, dynamic>>> getActivityStudents(
    String activityId,
  ) async {
    final activity = await supabase
        .from('activities')
        .select('grade, section')
        .eq('id', activityId)
        .single();

    final studentsRes = await supabase
        .from('profiles')
        .select('id, name, avatar_url')
        .eq('role', 'student')
        .eq('grade_level', activity['grade'])
        .eq('section', activity['section']);

    final submissionsRes = await supabase
        .from('activity_submissions')
        .select('id, activity_id, student_id, answer_text, file_url, grade')
        .eq('activity_id', activityId);

    final students = List<Map<String, dynamic>>.from(studentsRes);
    final submissions = List<Map<String, dynamic>>.from(submissionsRes);

    return students.map((student) {
      final matched = submissions
          .where((s) => s['student_id'] == student['id'])
          .toList();

      final submission = matched.isNotEmpty ? matched.first : null;

      return {
        'name': student['name'],
        'avatar_url': student['avatar_url'],
        'submission': submission,
      };
    }).toList();
  }

  Future<void> gradeSubmission(String submissionId, String grade) async {
    final res = await supabase
        .from('activity_submissions')
        .update({'grade': grade})
        .eq('id', submissionId)
        .select();
  }

  Future<Map<String, dynamic>?> getActivityById(String activityId) async {
    final response = await supabase
        .from('activities')
        .select()
        .eq('id', activityId)
        .maybeSingle();

    return response;
  }

  Future<void> updateActivity({
    required String activityId,
    required String title,
    required String instructions,
    required String grade,
    required String section,
    required String dueDate,
    required int maxSubmissions,
    String? fileUrl,
  }) async {
    await supabase
        .from('activities')
        .update({
          'topic': title,
          'description': instructions,
          'grade': grade,
          'section': section,
          'due_date': dueDate,
          'max_submissions': maxSubmissions,
          'file_url': fileUrl,
        })
        .eq('id', activityId);

    await supabase
        .from('activity_logs')
        .update({'title': title})
        .eq('reference_id', activityId)
        .eq('type', 'activity');
  }
}
