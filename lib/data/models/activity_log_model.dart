class ActivityLog {
  final String id;
  final String type;
  final String title;
  final String? grade;
  final String? section;
  final String teacherId;
  final String referenceId;
  final DateTime createdAt;

  ActivityLog({
    required this.id,
    required this.type,
    required this.title,
    this.grade,
    this.section,
    required this.teacherId,
    required this.referenceId,
    required this.createdAt,
  });

  factory ActivityLog.fromMap(Map<String, dynamic> map) {
    return ActivityLog(
      id: map['id'],
      type: map['type'],
      title: map['title'],
      grade: map['grade'],
      section: map['section'],
      teacherId: map['teacher_id'],
      referenceId: map['reference_id'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
