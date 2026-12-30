import 'package:material_ui/material_ui.dart';

import '../models/course.dart';

class CourseTile extends StatelessWidget {
  final Course course;
  final VoidCallback onDelete;

  const CourseTile({super.key, required this.course, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(course.grade)),
        title: Text(course.name),
        subtitle: Text(
          '${course.creditUnit} units, ${course.points.toStringAsFixed(0)} points',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Remove course',
          onPressed: onDelete,
        ),
      ),
    );
  }
}
