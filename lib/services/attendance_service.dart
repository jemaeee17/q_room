import 'package:supabase_flutter/supabase_flutter.dart';

class AttendanceService {
  final supabase = Supabase.instance.client;

  Future<String> saveAttendance(String studentId) async {
    try {
      final teacher = supabase.auth.currentUser;

      if (teacher == null) {
        return 'Teacher not logged in';
      }
      final relation = await supabase
          .from('teacher_students')
          .select()
          .eq('teacher_id', teacher.id)
          .eq('student_id', studentId)
          .maybeSingle();

      if (relation == null) {
        return 'Student is not assigned to you';
      }

      final oneHourAgo = DateTime.now()
          .subtract(const Duration(hours: 1))
          .toIso8601String();

      final existing = await supabase
          .from('attendance')
          .select()
          .eq('teacher_id', teacher.id)
          .eq('student_id', studentId)
          .gte('scanned_at', oneHourAgo)
          .maybeSingle();

      if (existing != null) {
        return 'Student already scanned. Please try again after an hour.';
      }
      await supabase.from('attendance').insert({
        'teacher_id': teacher.id,
        'student_id': studentId,
        'status': 'Present',
        'scanned_at': DateTime.now().toIso8601String(),
      });

      final student = await supabase
          .from('profiles')
          .select('name')
          .eq('id', studentId)
          .single();

      return '${student['name']} marked present';
    } catch (e) {
      return 'Error: $e';
    }
  }

  Future<List<Map<String, dynamic>>> getTeacherAttendance() async {
    try {
      final teacher = supabase.auth.currentUser;

      if (teacher == null) {
        return [];
      }

      final response = await supabase
          .from('attendance')
          .select(''',
            *,
            profiles!attendance_student_id_fkey (
              name,
              grade_level,
              section,
              avatar_url
            )
          ''')
          .eq('teacher_id', teacher.id)
          .order('scanned_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getTodayAttendance() async {
    try {
      final teacher = supabase.auth.currentUser;

      if (teacher == null) {
        return [];
      }
      final now = DateTime.now();

      final startOfDay = DateTime(
        now.year,
        now.month,
        now.day,
      ).toIso8601String();
      final response = await supabase
          .from('attendance')
          .select(''',
            *,
            profiles!attendance_student_id_fkey (
              name,
              grade_level,
              section,
              avatar_url
            )
          ''')
          .eq('teacher_id', teacher.id)
          .gte('scanned_at', startOfDay)
          .order('scanned_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, Map<String, List<Map<String, dynamic>>>>>
  getGroupedAttendance() async {
    try {
      final teacher = supabase.auth.currentUser;

      if (teacher == null) {
        return {};
      }
      final response = await supabase
          .from('attendance')
          .select('''
          *,
          profiles!attendance_student_id_fkey (
            name,
            grade_level,
            section,
            avatar_url
          )
        ''')
          .eq('teacher_id', teacher.id)
          .order('scanned_at', ascending: false);
      final Map<String, Map<String, List<Map<String, dynamic>>>> grouped = {};

      final Map<String, Map<String, dynamic>> latestPerStudent = {};

      for (final item in response) {
        final profile = item['profiles'];

        final studentId = item['student_id'];

        if (!latestPerStudent.containsKey(studentId)) {
          latestPerStudent[studentId] = {
            'name': profile['name'],
            'grade': profile['grade_level'],
            'section': profile['section'],
            'status': item['status'],
            'scanned_at': item['scanned_at'],
          };
        }
      }
      for (final student in latestPerStudent.values) {
        final grade = student['grade'] ?? 'Unknown';
        final section = student['section'] ?? 'Unknown';

        grouped.putIfAbsent(grade, () => {});
        grouped[grade]!.putIfAbsent(section, () => []);

        grouped[grade]![section]!.add(student);
      }

      return grouped;
    } catch (e) {
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> getStudentsAttendance({
    required String grade,
    required String section,
  }) async {
    try {
      final teacher = supabase.auth.currentUser;

      if (teacher == null) {
        return [];
      }

      final response = await supabase
          .from('attendance')
          .select('''
          *,
          profiles!attendance_student_id_fkey (
            name,
            grade_level,
            section,
            avatar_url
          )
        ''')
          .eq('teacher_id', teacher.id)
          .order('scanned_at', ascending: false);

      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(
        response,
      );

      final filtered = data.where((item) {
        final profile = item['profiles'];

        if (profile == null) return false;

        return profile['grade_level'].toString() == grade &&
            profile['section'].toString() == section;
      }).toList();

      return filtered;
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getStudentAttendance() async {
    try {
      final student = supabase.auth.currentUser;

      if (student == null) {
        return [];
      }

      final response = await supabase
          .from('attendance')
          .select('''
            id,
            scanned_at,
            status,
            teacher_id,
            student_id,
            teacher:profiles!teacher_id (
              name
            )
          ''')
          .eq('student_id', student.id)
          .order('scanned_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getTodayStudentsAttendance({
    required String grade,
    required String section,
  }) async {
    try {
      final teacher = supabase.auth.currentUser;

      if (teacher == null) {
        return [];
      }

      final now = DateTime.now();

      final startOfDay = DateTime(now.year, now.month, now.day);

      final endOfDay = startOfDay.add(const Duration(days: 1));

      final response = await supabase
          .from('attendance')
          .select('''
        *,
        profiles!attendance_student_id_fkey (
          name,
          grade_level,
          section,
          avatar_url
        )
      ''')
          .eq('teacher_id', teacher.id)
          .gte('scanned_at', startOfDay.toIso8601String())
          .lt('scanned_at', endOfDay.toIso8601String())
          .order('scanned_at', ascending: false);

      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(
        response,
      );

      final filtered = data.where((item) {
        final profile = item['profiles'];

        if (profile == null) return false;

        return profile['grade_level'].toString() == grade &&
            profile['section'].toString() == section;
      }).toList();

      return filtered;
    } catch (e) {
      return [];
    }
  }
}
