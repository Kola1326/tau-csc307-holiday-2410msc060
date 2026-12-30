import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import 'app_dropdown.dart';

/// Owns its own inputs and hands a finished Course back to the parent.
class AddCourseForm extends StatefulWidget {
  final ValueChanged<Course> onAdd;

  const AddCourseForm({super.key, required this.onAdd});

  @override
  State<AddCourseForm> createState() => _AddCourseFormState();
}

class _AddCourseFormState extends State<AddCourseForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _units = TextEditingController();
  String _grade = 'A';

  @override
  void dispose() {
    _name.dispose();
    _units.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onAdd(
      Course(
        name: _name.text.trim().toUpperCase(),
        creditUnit: int.parse(_units.text.trim()),
        grade: _grade,
      ),
    );
    _name.clear();
    _units.clear();
    setState(() => _grade = 'A');
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'Course'),
            validator: (v) => v!.trim().isEmpty ? 'Enter a course code' : null,
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _units,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Units'),
                  validator: (v) {
                    final n = int.tryParse(v!.trim());
                    return n == null || n < 1 || n > 6 ? 'Enter 1 to 6' : null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: AppDropdown(
                  label: 'Grade',
                  value: _grade,
                  options: kGradePoints.keys,
                  onChanged: (g) => setState(() => _grade = g),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.add),
            label: const Text('Add course'),
          ),
        ],
      ),
    );
  }
}
