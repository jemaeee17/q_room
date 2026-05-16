import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class LessonService {
  final supabase = Supabase.instance.client;

  Future<void> uploadLesson({
    required String topic,
    required String grade,
    required String section,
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

    await supabase.storage.from('lessons').uploadBinary(path, bytes);

    final fileUrl = supabase.storage.from('lessons').getPublicUrl(path);

    final lessonRes = await supabase
        .from('lessons')
        .insert({
          'topic': topic,
          'file_url': fileUrl,
          'grade': grade,
          'section': section,
          'teacher_id': user.id,
        })
        .select('id')
        .single();

    final lessonId = lessonRes['id'];

    await supabase.from('activity_logs').insert({
      'type': 'lesson',
      'title': topic,
      'grade': grade,
      'section': section,
      'teacher_id': user.id,
      'reference_id': lessonId,
    });
  }

  Future<List<Map<String, dynamic>>> getStudentLessons() async {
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

    final lessons = await supabase
        .from('lessons')
        .select()
        .eq('grade', grade)
        .eq('section', section)
        .inFilter('teacher_id', teacherIds)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(lessons);
  }

  Future<void> updateLesson({
    required String lessonId,
    required String topic,
    required String grade,
    required String section,
    String? fileUrl,
  }) async {

    final lessonUpdate = await supabase
        .from('lessons')
        .update({
      'topic': topic,
      'grade': grade,
      'section': section,
      'file_url': fileUrl,
    })
        .eq('id', lessonId)
        .select();

    final logUpdate = await supabase
        .from('activity_logs')
        .update({
      'title': topic,
      'grade': grade,
      'section': section,
    })
        .eq('reference_id', lessonId)
        .eq('type', 'lesson')
        .select();
  }

  Future<void> deleteLesson(String lessonId) async {
    await supabase
        .from('activity_logs')
        .delete()
        .eq('reference_id', lessonId)
        .eq('type', 'lesson');

    await supabase.from('lessons').delete().eq('id', lessonId);
  }

  Future<Map<String, dynamic>?> getLessonById(String lessonId) async {
    final response = await supabase
        .from('lessons')
        .select()
        .eq('id', lessonId)
        .maybeSingle();

    return response;
  }
}
