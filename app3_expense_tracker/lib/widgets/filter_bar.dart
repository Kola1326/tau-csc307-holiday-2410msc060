import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';

class FilterBar extends StatelessWidget {
  final String? category;
  final TransactionType? type;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<TransactionType?> onTypeChanged;

  const FilterBar({
    super.key,
    required this.category,
    required this.type,
    required this.onCategoryChanged,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _dropdown<String?>('Category', category, {
            null: 'All',
            for (final c in kCategories) c: c,
          }, onCategoryChanged),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _dropdown<TransactionType?>('Type', type, const {
            null: 'All',
            TransactionType.income: 'Income',
            TransactionType.expense: 'Expense',
          }, onTypeChanged),
        ),
      ],
    );
  }

  Widget _dropdown<T>(
    String label,
    T value,
    Map<T, String> options,
    ValueChanged<T> onChanged,
  ) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          isExpanded: true,
          items: [
            for (final entry in options.entries)
              DropdownMenuItem<T>(value: entry.key, child: Text(entry.value)),
          ],
          onChanged: (v) => onChanged(v as T),
        ),
      ),
    );
  }
}
