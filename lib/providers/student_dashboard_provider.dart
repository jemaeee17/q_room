import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:q_room/data/models/student_params.dart';

final studentDashboardProvider =
    FutureProvider.family<Map<String, dynamic>, StudentParams>((
      ref,
      params,
    ) async {
      final supabase = Supabase.instance.client;

      final lessons = await supabase
          .from('lessons')
          .select()
          .eq('grade', params.grade)
          .eq('section', params.section);

      final quizzes = await supabase
          .from('quizzes')
          .select()
          .eq('grade', params.grade)
          .eq('section', params.section);

      final activities = await supabase
          .from('activities')
          .select()
          .eq('grade', params.grade)
          .eq('section', params.section);

      final activitySubmissions = await supabase
          .from('activity_submissions')
          .select()
          .eq('student_id', params.studentId);

      List<Map<String, dynamic>> recent = [];

      for (var lesson in lessons) {
        recent.add({
          'title': lesson['topic'] ?? 'Lesson',
          'time': lesson['created_at'],
          'type': 'Lesson uploaded',
        });
      }

      for (var activity in activities) {
        recent.add({
          'title': activity['topic'] ?? 'Activity',
          'time': activity['created_at'],
          'type': 'Activity posted',
        });
      }

      for (var submission in activitySubmissions) {
        final activity = await supabase
            .from('activities')
            .select('topic')
            .eq('id', submission['activity_id'])
            .maybeSingle();

        recent.add({
          'title': activity?['topic'] ?? 'Activity',
          'time': submission['submitted_at'],
          'type': 'Activity submitted',
        });
      }

      recent.sort(
        (a, b) => DateTime.parse(
          b['time'].toString(),
        ).compareTo(DateTime.parse(a['time'].toString())),
      );

      return {'recent': recent, 'quizzes': quizzes, 'activities': activities};
    });
