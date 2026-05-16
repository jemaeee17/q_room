import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final classesProvider = FutureProvider.autoDispose<Map<String, List<String>>>((
  ref,
) async {
  final supabase = Supabase.instance.client;

  final user = supabase.auth.currentUser;

  if (user == null) {
    return {};
  }

  final response = await supabase
      .from('teacher_students')
      .select(
        'student:profiles!teacher_students_student_id_fkey(grade_level, section)',
      )
      .eq('teacher_id', user.id);

  final Map<String, Set<String>> temp = {};

  for (final row in response) {
    final student = row['student'];

    if (student == null) continue;

    final grade = student['grade_level'];
    final section = student['section'];

    if (grade == null || section == null) continue;

    temp.putIfAbsent(grade.toString(), () => <String>{});

    temp[grade.toString()]!.add(section.toString());
  }

  return temp.map((key, value) => MapEntry(key, value.toList()..sort()));
});
