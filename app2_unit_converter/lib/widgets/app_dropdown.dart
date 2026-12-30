import 'package:material_ui/material_ui.dart';

/// Outlined dropdown used for both units and grades.
class AppDropdown extends StatelessWidget {
  final String label;
  final String value;
  final Iterable<String> options;
  final ValueChanged<String> onChanged;

  const AppDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          isExpanded: true,
          items: [
            for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: (v) => onChanged(v!),
        ),
      ),
    );
  }
}
