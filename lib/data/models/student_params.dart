class StudentParams {
  final String grade;
  final String section;
  final String studentId;

  const StudentParams({
    required this.grade,
    required this.section,
    required this.studentId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is StudentParams &&
              runtimeType == other.runtimeType &&
              grade == other.grade &&
              section == other.section &&
              studentId == other.studentId;

  @override
  int get hashCode =>
      grade.hashCode ^
      section.hashCode ^
      studentId.hashCode;
}