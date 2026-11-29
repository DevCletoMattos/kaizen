import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/habit_colors.dart';
import '../../../../core/theme/habit_icons.dart';
import '../habit_providers.dart';
import 'check_in_button.dart';

/// Card da lista: ícone, nome, sequência e o botão de check-in à direita.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onCheckIn,
  });

  final HabitListItem item;
  final VoidCallback onTap;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habit = item.habit;
    final colorKey =
        HabitColor.values.asNameMap()[habit.color] ?? HabitColor.green;
    final color = theme.extension<HabitColors>()!.of(colorKey);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(habitIconOf(habit.icon), color: color),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(habit.name, style: theme.textTheme.titleMedium),
                    Text(
                      _streakLabel(item.streak),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CheckInButton(
                key: Key('checkin-button-${habit.id}'),
                done: item.doneToday,
                color: color,
                habitName: habit.name,
                onPressed: onCheckIn,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _streakLabel(int days) => switch (days) {
  0 => 'Comece hoje',
  1 => '🔥 1 dia',
  _ => '🔥 $days dias',
};
