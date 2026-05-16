class QuizModel {
  final String id;
  final String title;
  final String subject;
  final String grade;
  final String section;
  final String teacherId;
  final DateTime createdAt;
  final DateTime? dueDate;

  QuizModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.grade,
    required this.section,
    required this.teacherId,
    required this.createdAt,
    this.dueDate,
  });

  factory QuizModel.fromMap(Map<String, dynamic> map) {
    return QuizModel(
      id: map['id'],
      title: map['title'] ?? '',
      subject: map['subject'] ?? '',
      grade: map['grade'] ?? '',
      section: map['section'] ?? '',
      teacherId: map['teacher_id'],
      createdAt: DateTime.parse(map['created_at']),
      dueDate: map['due_date'] != null
          ? DateTime.parse(map['due_date'])
          : null,
    );
  }
}
