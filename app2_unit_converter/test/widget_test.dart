import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app2_unit_converter/main.dart';
import 'package:app2_unit_converter/models/course.dart';
import 'package:app2_unit_converter/services/converter.dart';
import 'package:app2_unit_converter/services/gpa_calculator.dart';

void main() {
  test('CGPA is weighted by units', () {
    // 20 units of C gives a 3.00 GPA.
    final courses = List.generate(
      4,
      (_) => const Course(name: 'X', creditUnit: 5, grade: 'C'),
    );
    expect(computeGpa(courses), 3);
    expect(
      computeCgpa(previousCgpa: 4, previousUnits: 60, courses: courses),
      3.75,
    );
  });

  test('conversion input and formatting edge cases', () {
    expect(parseFinite('NaN'), isNull);
    expect(formatNumber(1e30), contains('e+30'));
    expect(formatNumber(100), '100');
    expect(
      Converter.validate(UnitCategory.temperature, '°C', -300),
      isNotNull,
    );
  });

  testWidgets('courses survive a tab switch at 360px', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Course'),
      'CSC301',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Units'), '3');
    await tester.ensureVisible(find.text('Add course'));
    await tester.tap(find.text('Add course'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Converter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CGPA'));
    await tester.pumpAndSettle();
    expect(find.text('CSC301'), findsOneWidget);
  });
}
