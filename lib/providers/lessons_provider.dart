import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:q_room/data/models/lesson_model.dart';
import 'package:q_room/data/models/student_params.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final lessonsProvider = FutureProvider.family<List<Lesson>, StudentParams>((
  ref,
  params,
) async {
  final supabase = Supabase.instance.client;

  final response = await supabase
      .from('lessons')
      .select()
      .eq('grade', params.grade)
      .eq('section', params.section)
      .order('created_at', ascending: false);

  return (response as List).map((e) => Lesson.fromMap(e)).toList();
});
