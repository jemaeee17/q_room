import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:q_room/data/models/student_params.dart';
import 'package:q_room/data/models/profile_model.dart';

final studentsProvider = FutureProvider.family<List<Profile>, StudentParams>((
    ref,
    params,
    ) async {
  final supabase = Supabase.instance.client;
  final user = supabase.auth.currentUser;

  if (user == null) {
    throw Exception("User not logged in");
  }

  final response = await supabase
      .from('teacher_students')
      .select(
    'student:profiles!teacher_students_student_id_fkey(*)',
  )
      .eq('teacher_id', user.id)
      .eq('student.grade_level', params.grade)
      .eq('student.section', params.section);

  return (response as List)
      .where((e) => e['student'] != null)
      .map((e) => Profile.fromMap(e['student']))
      .toList();
});