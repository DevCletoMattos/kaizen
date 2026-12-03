import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/habit_colors.dart';
import '../../../../core/theme/habit_icons.dart';
import '../../domain/habit.dart';

/// Tamanho de cada opção: a área de toque mínima de acessibilidade.
const _optionSize = 48.0;

/// Grade com os ícones de hábito (ver `IconPicker` em docs/DESIGN_SYSTEM.md).
///
/// O ícone escolhido aparece na [color] do hábito, com borda, para o
/// usuário já ver como ele vai ficar na lista.
class HabitIconPicker extends StatelessWidget {
  const HabitIconPicker({
    super.key,
    required this.selected,
    required this.color,
    required this.onChanged,
  });

  final String selected;
  final Color color;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final key in habitIconKeys)
          _Option(
            key: Key('icon-$key'),
            label: habitIconLabel(key),
            selected: key == selected,
            onTap: () => onChanged(key),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: key == selected
                  ? BorderSide(color: color, width: 2)
                  : BorderSide.none,
            ),
            fill: key == selected
                ? color.withValues(alpha: 0.15)
                : scheme.surfaceContainer,
            child: Icon(
              habitIconOf(key),
              color: key == selected ? color : scheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// Linha com as cores de hábito (ver `ColorPicker` em docs/DESIGN_SYSTEM.md).
///
/// A cor escolhida ganha um ✓, para não depender só da cor.
class HabitColorPicker extends StatelessWidget {
  const HabitColorPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final key in habitColorKeys)
          _Option(
            key: Key('color-$key'),
            label: habitColorLabel(key),
            selected: key == selected,
            onTap: () => onChanged(key),
            shape: CircleBorder(
              side: key == selected
                  ? BorderSide(color: theme.colorScheme.onSurface, width: 2)
                  : BorderSide.none,
            ),
            fill: habitColorOf(theme, key),
            child: key == selected
                ? Icon(Icons.check_rounded, color: theme.colorScheme.surface)
                : null,
          ),
      ],
    );
  }
}

/// Uma opção tocável dos seletores, com o estado "selecionado" anunciado
/// pelo leitor de tela.
class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.shape,
    required this.fill,
    this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final ShapeBorder shape;
  final Color fill;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: _optionSize,
        child: Material(
          color: fill,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
