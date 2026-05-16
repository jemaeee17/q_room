import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:q_room/data/models/activity_log_model.dart';

class ActivityLogService {
  final supabase = Supabase.instance.client;

  Future<List<ActivityLog>> getLogs() async {
    final user = supabase.auth.currentUser;

    if (user == null) throw Exception("Not logged in");

    final response = await supabase
        .from('activity_logs')
        .select()
        .eq('teacher_id', user.id)
        .order('created_at', ascending: false)
        .limit(10);

    return response.map<ActivityLog>((e) => ActivityLog.fromMap(e)).toList();
  }

  Future<List<ActivityLog>> getLogsByType(String type) async {
    final user = supabase.auth.currentUser;

    if (user == null) throw Exception("Not logged in");

    final response = await supabase
        .from('activity_logs')
        .select()
        .eq('teacher_id', user.id)
        .eq('type', type)
        .order('created_at', ascending: false);

    return response.map<ActivityLog>((e) => ActivityLog.fromMap(e)).toList();
  }
}
