class StudentAnswerModel {
  final String id;
  final String submissionId;
  final String questionId;
  final String choiceId;
  final bool isCorrect;

  StudentAnswerModel({
    required this.id,
    required this.submissionId,
    required this.questionId,
    required this.choiceId,
    required this.isCorrect,
  });

  factory StudentAnswerModel.fromMap(Map<String, dynamic> map) {
    return StudentAnswerModel(
      id: map['id'],
      submissionId: map['submission_id'],
      questionId: map['question_id'],
      choiceId: map['choice_id'],
      isCorrect: map['is_correct'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'submission_id': submissionId,
      'question_id': questionId,
      'choice_id': choiceId,
      'is_correct': isCorrect,
    };
  }
}
