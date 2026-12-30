import '../models/course.dart';

int totalUnits(List<Course> courses) =>
    courses.fold(0, (sum, c) => sum + c.creditUnit);

double totalPoints(List<Course> courses) =>
    courses.fold(0.0, (sum, c) => sum + c.points);

/// GPA = total points / total units (0 when there are no courses).
double computeGpa(List<Course> courses) {
  final units = totalUnits(courses);
  return units == 0 ? 0 : totalPoints(courses) / units;
}

/// CGPA weights the old record by its units, so it is never a plain average.
double computeCgpa({
  required double previousCgpa,
  required int previousUnits,
  required List<Course> courses,
}) {
  final units = previousUnits + totalUnits(courses);
  if (units == 0) return 0;
  return (previousCgpa * previousUnits + totalPoints(courses)) / units;
}
