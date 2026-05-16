import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class ActivitySubmissionService {
  final supabase = Supabase.instance.client;

  Future<Map<String, dynamic>> submitActivity({
    required String activityId,
    required String answerText,
    File? file,
  }) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    String? fileUrl;
    String? originalName;

    if (file != null) {
      final bytes = await file.readAsBytes();

      final originalName = file.path.split('/').last;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = "${user.id}/${timestamp}_$originalName";

      await supabase.storage
          .from('submissions')
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );

      fileUrl = supabase.storage.from('submissions').getPublicUrl(path);
    }

    final res = await supabase
        .from('activity_submissions')
        .insert({
          'activity_id': activityId,
          'student_id': user.id,
          'answer_text': answerText,
          'file_url': fileUrl,
          'file_name': originalName,

          'submitted_at': DateTime.now().toUtc().toIso8601String(),
        })
        .select()
        .single();

    return res;
  }

  Future<Map<String, dynamic>?> getMySubmission(String activityId) async {
    final user = supabase.auth.currentUser;

    if (user == null) throw Exception("User not logged in");

    final res = await supabase
        .from('activity_submissions')
        .select()
        .eq('activity_id', activityId)
        .eq('student_id', user.id)
        .order('submitted_at', ascending: false)
        .limit(1);

    if (res.isEmpty) return null;

    return res.first;
  }
}
