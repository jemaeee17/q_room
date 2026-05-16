import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_room/services/attendance_service.dart';
import 'package:q_room/data/models/attendance_params.dart';

final attendanceServiceProvider = Provider<AttendanceService>((ref) {
  return AttendanceService();
});

final attendanceProvider =
    FutureProvider.family<List<Map<String, dynamic>>, AttendanceParams>((
      ref,
      params,
    ) async {
      final service = ref.watch(attendanceServiceProvider);

      return service.getStudentsAttendance(
        grade: params.grade,
        section: params.section,
      );
    });

final studentAttendanceProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final service = ref.watch(attendanceServiceProvider);

      return service.getStudentAttendance();
    });
