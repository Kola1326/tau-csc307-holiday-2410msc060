import 'package:material_ui/material_ui.dart';

class AppTheme {
  static ThemeData build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: Colors.orange,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        errorMaxLines: 3,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerHighest,
      ),
    );
  }

  // Darker shades on light backgrounds, lighter shades on dark ones.
  static Color income(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light
          ? Colors.green.shade800
          : Colors.green.shade300;

  static Color expense(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light
          ? Colors.red.shade800
          : Colors.red.shade300;
}
