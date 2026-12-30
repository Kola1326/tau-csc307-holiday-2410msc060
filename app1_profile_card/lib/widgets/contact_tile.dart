import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A contact detail that is copied to the clipboard when tapped.
class ContactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const ContactTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  Future<void> _copy(BuildContext context) async {
    var message = '$label copied';
    try {
      await Clipboard.setData(ClipboardData(text: value));
    } catch (_) {
      // Some browsers refuse clipboard access.
      message = 'Could not copy $label';
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars() // show only the latest message
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(label, style: theme.textTheme.labelMedium),
      subtitle: Text(value, style: theme.textTheme.bodyMedium),
      trailing: const Icon(Icons.copy, size: 16),
      onTap: () => _copy(context),
    );
  }
}
