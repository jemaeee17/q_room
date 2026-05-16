class QuestionModel {
  final String id;
  final String question;
  final List<String> choices;
  final String correctLabel;

  QuestionModel({
    required this.id,
    required this.question,
    required this.choices,
    required this.correctLabel,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'choices': choices,
      'correctLabel': correctLabel,
    };
  }
}
