/// The 5-point grading scale. This is the only place it is defined.
const Map<String, double> kGradePoints = {
  'A': 5, 'B': 4, 'C': 3, 'D': 2, 'E': 1, 'F': 0,
};

class Course {
  final String name;
  final int creditUnit;
  final String grade;

  const Course({
    required this.name,
    required this.creditUnit,
    required this.grade,
  });

  double get gradePoint => kGradePoints[grade]!;
  double get points => creditUnit * gradePoint;
}
