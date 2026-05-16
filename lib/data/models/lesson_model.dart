class Lesson {
  final String id;
  final String topic;
  final String fileUrl;
  final String grade;
  final String section;
  final String teacherId;
  final DateTime createdAt;

  Lesson({
    required this.id,
    required this.topic,
    required this.fileUrl,
    required this.grade,
    required this.section,
    required this.teacherId,
    required this.createdAt,
  });

  factory Lesson.fromMap(Map<String, dynamic> map) {
    return Lesson(
      id: map['id'],
      topic: map['topic'] ?? '',
      fileUrl: map['file_url'] ?? '',
      grade: map['grade'] ?? '',
      section: map['section'] ?? '',
      teacherId: map['teacher_id'] ?? '',
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'topic': topic,
      'file_url': fileUrl,
      'grade': grade,
      'section': section,
      'teacher_id': teacherId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
