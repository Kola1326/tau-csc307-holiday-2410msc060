import 'package:material_ui/material_ui.dart';

class EmptyState extends StatelessWidget {
  final String message;
  final VoidCallback? onClearFilters;

  const EmptyState({super.key, required this.message, this.onClearFilters});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 96),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.receipt_long_outlined, size: 56),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
          if (onClearFilters != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onClearFilters,
              child: const Text('Clear filters'),
            ),
          ],
        ],
      ),
    );
  }
}
