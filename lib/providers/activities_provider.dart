import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:q_room/data/models/activity_model.dart';
import 'package:q_room/data/models/student_params.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final activitiesProvider = FutureProvider.family<List<Activity>, StudentParams>(
  (ref, params) async {
    final supabase = Supabase.instance.client;

    final response = await supabase
        .from('activities')
        .select()
        .eq('grade', params.grade)
        .eq('section', params.section)
        .order('created_at', ascending: false);

    return (response as List).map((e) => Activity.fromMap(e)).toList();
  },
);
