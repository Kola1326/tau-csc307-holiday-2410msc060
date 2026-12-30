import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../services/gpa_calculator.dart';
import '../widgets/add_course_form.dart';
import '../widgets/course_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/previous_record_form.dart';
import '../widgets/result_card.dart';
import '../widgets/section_header.dart';

class CgpaTab extends StatefulWidget {
  const CgpaTab({super.key});

  @override
  State<CgpaTab> createState() => _CgpaTabState();
}

// The mixin stops TabBarView from discarding the courses on a tab switch.
class _CgpaTabState extends State<CgpaTab> with AutomaticKeepAliveClientMixin {
  final List<Course> _courses = [];
  final _prevCgpa = TextEditingController();
  final _prevUnits = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _prevCgpa.dispose();
    _prevUnits.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // required by the keep-alive mixin
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PreviousRecordForm(
                cgpaController: _prevCgpa,
                unitsController: _prevUnits,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 16),
              AddCourseForm(
                onAdd: (course) => setState(() => _courses.add(course)),
              ),
              const SizedBox(height: 16),
              ..._buildResults(),
              const SizedBox(height: 16),
              ..._buildCourseList(),
            ],
          ),
        ),
      ),
    );
  }

  /// Always shows GPA; shows CGPA only when it can be calculated exactly.
  List<Widget> _buildResults() {
    final cgpa = parseCgpa(_prevCgpa.text);
    final units = parseUnits(_prevUnits.text);
    final usedPrevious =
        _prevCgpa.text.trim().isNotEmpty || _prevUnits.text.trim().isNotEmpty;

    return [
      ResultCard(
        label: 'Current GPA',
        value: _courses.isEmpty
            ? '–'
            : computeGpa(_courses).toStringAsFixed(2),
        icon: Icons.school_outlined,
      ),
      if (usedPrevious) ...[
        const SizedBox(height: 8),
        if (cgpa == null || units == null)
          const EmptyState(
            message: 'Enter a valid previous CGPA and total units for CGPA.',
          )
        else if (_courses.isEmpty)
          const EmptyState(message: 'Add this semester’s courses for CGPA.')
        else
          ResultCard(
            label: 'New CGPA',
            value: computeCgpa(
              previousCgpa: cgpa,
              previousUnits: units,
              courses: _courses,
            ).toStringAsFixed(2),
            icon: Icons.workspace_premium_outlined,
          ),
      ],
    ];
  }

  List<Widget> _buildCourseList() {
    if (_courses.isEmpty) {
      return const [EmptyState(message: 'No courses yet. Add one above.')];
    }
    return [
      SectionHeader(title: 'Courses (${_courses.length})'),
      const SizedBox(height: 8),
      for (final course in _courses) ...[
        CourseTile(
          course: course,
          onDelete: () => setState(() => _courses.remove(course)),
        ),
        const SizedBox(height: 8),
      ],
      // Wrap moves the second total to a new line instead of overflowing.
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 16,
        children: [
          Text('Total units: ${totalUnits(_courses)}'),
          Text('Total points: ${totalPoints(_courses).toStringAsFixed(0)}'),
        ],
      ),
    ];
  }
}
