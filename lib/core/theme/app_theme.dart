import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';
import 'habit_colors.dart';

/// Temas claro e escuro gerados a partir da cor semente do design system.
abstract final class AppTheme {
  static const seedColor = Color(0xFF2E7D5B);

  static ThemeData light() =>
      _build(ColorScheme.fromSeed(seedColor: seedColor), HabitColors.light);

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(seedColor: seedColor, brightness: Brightness.dark),
    HabitColors.dark,
  );

  static ThemeData _build(ColorScheme scheme, HabitColors habitColors) {
    return ThemeData(
      colorScheme: scheme,
      extensions: [habitColors],
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainer,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}
