class AttendanceParams {
  final String grade;
  final String section;

  const AttendanceParams({
    required this.grade,
    required this.section,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is AttendanceParams &&
              runtimeType == other.runtimeType &&
              grade == other.grade &&
              section == other.section;

  @override
  int get hashCode =>
      grade.hashCode ^ section.hashCode;
}