import 'package:material_ui/material_ui.dart';

import '../services/converter.dart';

/// Valid CGPA is 0 to 5; anything else gives null.
double? parseCgpa(String text) {
  final v = parseFinite(text);
  return v != null && v >= 0 && v <= 5 ? v : null;
}

/// Valid previous units is a whole number from 1 to 1000.
int? parseUnits(String text) {
  final v = int.tryParse(text.trim());
  return v != null && v >= 1 && v <= 1000 ? v : null;
}

class PreviousRecordForm extends StatelessWidget {
  final TextEditingController cgpaController;
  final TextEditingController unitsController;
  final VoidCallback onChanged;

  const PreviousRecordForm({
    super.key,
    required this.cgpaController,
    required this.unitsController,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        title: const Text('Previous record'),
        subtitle: const Text('Fill both fields to get your CGPA'),
        childrenPadding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: cgpaController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Previous CGPA'),
            autovalidateMode: AutovalidateMode.always,
            validator: (v) => v!.trim().isEmpty || parseCgpa(v) != null
                ? null
                : 'Enter a number from 0 to 5',
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: unitsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Total previous units'),
            autovalidateMode: AutovalidateMode.always,
            validator: (v) => v!.trim().isEmpty || parseUnits(v) != null
                ? null
                : 'Enter a whole number from 1 to 1000',
            onChanged: (_) => onChanged(),
          ),
        ],
      ),
    );
  }
}
