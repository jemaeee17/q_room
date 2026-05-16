class AttendanceModel {
  final String id;
  final String teacherId;
  final String studentId;
  final DateTime scannedAt;
  final String status;

  AttendanceModel({
    required this.id,
    required this.teacherId,
    required this.studentId,
    required this.scannedAt,
    required this.status,
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'],
      teacherId: map['teacher_id'],
      studentId: map['student_id'],
      scannedAt: DateTime.parse(map['scanned_at']),
      status: map['status'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teacher_id': teacherId,
      'student_id': studentId,
      'scanned_at': scannedAt.toIso8601String(),
      'status': status,
    };
  }
}
