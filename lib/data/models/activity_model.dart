class Activity {
  final String id;
  final String topic;
  final String? description;
  final DateTime? dueDate;
  final String? fileUrl;
  final String grade;
  final String section;
  final String teacherId;

  Activity({
    required this.id,
    required this.topic,
    this.description,
    this.dueDate,
    this.fileUrl,
    required this.grade,
    required this.section,
    required this.teacherId,
  });

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'],
      topic: map['topic'],
      description: map['description'],
      dueDate: map['due_date'] != null
          ? DateTime.parse(map['due_date'])
          : null,
      fileUrl: map['file_url'],
      grade: map['grade'],
      section: map['section'],
      teacherId: map['teacher_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'topic': topic,
      'description': description,
      'due_date': dueDate?.toIso8601String(),
      'file_url': fileUrl,
      'grade': grade,
      'section': section,
      'teacher_id': teacherId,
    };
  }
}
