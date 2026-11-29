import 'package:material_ui/material_ui.dart';

/// Círculo de 40 dp que marca o check-in do dia (ver docs/DESIGN_SYSTEM.md).
///
/// Feito: preenchido com a cor do hábito e com ✓, para não depender só da
/// cor. Não feito: só a borda.
class CheckInButton extends StatelessWidget {
  const CheckInButton({
    super.key,
    required this.done,
    required this.color,
    required this.habitName,
    required this.onPressed,
  });

  final bool done;
  final Color color;
  final String habitName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onPressed,
      tooltip: done
          ? 'Desmarcar $habitName de hoje'
          : 'Marcar $habitName como feito',
      isSelected: done,
      icon: const SizedBox.square(dimension: 24),
      selectedIcon: Icon(Icons.check_rounded, color: scheme.surface),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(40),
        backgroundColor: done ? color : null,
        side: done ? BorderSide.none : BorderSide(color: scheme.outline),
      ),
    );
  }
}
