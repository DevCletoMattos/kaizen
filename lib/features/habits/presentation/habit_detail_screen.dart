import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/habit_colors.dart';
import '../../../core/theme/habit_icons.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/date_labels.dart';
import '../domain/habit.dart';
import '../domain/month_calendar.dart';
import 'habit_providers.dart';
import 'widgets/month_calendar.dart';

/// Tela 3: detalhe do hábito com as sequências e o calendário do mês
/// (US08, US09, US10 e US07).
class HabitDetailScreen extends ConsumerWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final int habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(habitDetailProvider(habitId));
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (detail) {
          AsyncData(value: final d?) => d.habit.name,
          _ => 'Hábito',
        }),
        actions: [
          if (detail case AsyncData(value: final d?)) ...[
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/habit/$habitId/edit'),
            ),
            IconButton(
              tooltip: 'Excluir',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _confirmDelete(context, ref, d.habit),
            ),
          ],
        ],
      ),
      body: switch (detail) {
        AsyncData(value: final d?) => _DetailBody(detail: d),
        AsyncData() => const _Message('Hábito não encontrado.'),
        AsyncError() => const _Message(
          'Não foi possível carregar este hábito.',
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  /// Pede confirmação antes de excluir (US03): o histórico não volta.
  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Habit habit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir hábito?'),
        content: Text(
          '"${habit.name}" e todos os seus check-ins serão apagados. '
          'Não dá para desfazer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(habitsProvider.notifier).delete(habit.id);
    if (context.mounted) context.pop();
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.detail});

  final HabitDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final today = ref.watch(clockProvider)();
    final habit = detail.habit;
    final color = habitColorOf(theme, habit.color);
    final thisMonth = checkInsInMonth(detail.checkIns, today.year, today.month);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _Header(
          icon: habitIconOf(habit.icon),
          color: color,
          createdAt: habit.createdAt,
          reminderTime: habit.reminderTime,
        ),
        const SizedBox(height: AppSpacing.lg),
        _StreakBanner(days: detail.currentStreak),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'Melhor sequência',
                value: daysLabel(detail.bestStreak),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StatTile(label: 'Neste mês', value: daysLabel(thisMonth)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: MonthCalendar(
              checkIns: detail.checkIns,
              today: today,
              firstDay: habit.createdAt,
              color: color,
              onDayTap: (day) => ref
                  .read(habitDetailProvider(habit.id).notifier)
                  .toggleDay(day),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Toque em um dia para marcar ou desmarcar.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Ícone do hábito e as informações fixas: desde quando e o lembrete.
class _Header extends StatelessWidget {
  const _Header({
    required this.icon,
    required this.color,
    required this.createdAt,
    required this.reminderTime,
  });

  final IconData icon;
  final Color color;
  final DateTime createdAt;
  final String? reminderTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Row(
      children: [
        CircleAvatar(
          radius: AppSpacing.lg,
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Desde ${fullDateLabel(createdAt)}', style: secondary),
              Text(
                reminderTime == null
                    ? 'Sem lembrete'
                    : 'Lembrete às $reminderTime',
                style: secondary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Faixa de destaque com a sequência atual, como no Figma.
class _StreakBanner extends StatelessWidget {
  const _StreakBanner({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onPrimary = theme.colorScheme.onPrimary;
    return Card(
      color: theme.colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(Icons.local_fire_department_rounded, color: onPrimary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$days',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: onPrimary,
                    ),
                  ),
                  Text(
                    days == 1 ? 'dia em sequência' : 'dias em sequência',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: onPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    days == 0
                        ? 'Marque hoje e comece uma nova sequência.'
                        : 'Um pouco a cada dia já é uma conquista.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cartão pequeno com um número, como "Conclusão" e "Consistência" no Figma.
class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(text, textAlign: TextAlign.center),
      ),
    );
  }
}
