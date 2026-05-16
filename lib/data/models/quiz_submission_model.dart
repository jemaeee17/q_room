class QuizSubmissionModel {
  final String id;
  final String quizId;
  final String studentId;
  final int score;
  final int total;
  final DateTime submittedAt;

  QuizSubmissionModel({
    required this.id,
    required this.quizId,
    required this.studentId,
    required this.score,
    required this.total,
    required this.submittedAt,
  });

  factory QuizSubmissionModel.fromMap(Map<String, dynamic> map) {
    return QuizSubmissionModel(
      id: map['id'],
      quizId: map['quiz_id'],
      studentId: map['student_id'],
      score: map['score'] ?? 0,
      total: map['total'] ?? 0,
      submittedAt: DateTime.parse(map['submitted_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'quiz_id': quizId,
      'student_id': studentId,
      'score': score,
      'total': total,
      'submitted_at': submittedAt.toIso8601String(),
    };
  }
}
