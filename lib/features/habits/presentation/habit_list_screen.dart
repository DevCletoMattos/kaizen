import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/date_labels.dart';
import '../domain/today_progress.dart';
import 'habit_providers.dart';
import 'widgets/habit_card.dart';
import 'widgets/today_progress_card.dart';
import 'widgets/week_strip.dart';

/// Tela 1, "Hoje": a semana, o progresso do dia e os hábitos com o
/// check-in (US04, US05 e US06), no estilo do Figma.
///
/// Sem `AppBar`: o cabeçalho rola junto com o resto, como no design.
class HabitListScreen extends ConsumerWidget {
  const HabitListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final today = ref.watch(clockProvider)();

    return Scaffold(
      body: SafeArea(
        child: switch (habits) {
          AsyncData(value: final items) => _TodayView(
            items: items,
            today: today,
          ),
          AsyncError() => const _Message(
            'Não foi possível carregar seus hábitos.',
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _TodayView extends ConsumerWidget {
  const _TodayView({required this.items, required this.today});

  final List<HabitListItem> items;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = items.where((item) => item.doneToday).length;
    // Dias em que pelo menos um hábito foi feito.
    final activeDays = {for (final item in items) ...item.checkIns};

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _Header(today: today),
        const SizedBox(height: AppSpacing.lg),
        WeekStrip(days: weekOf(today), today: today, activeDays: activeDays),
        const SizedBox(height: AppSpacing.lg),
        if (items.isEmpty)
          const _EmptyState()
        else ...[
          TodayProgressCard(done: done, total: items.length),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(count: items.length),
          const SizedBox(height: AppSpacing.sm),
          for (final item in items) ...[
            HabitCard(
              item: item,
              onTap: () => context.go('/habit/${item.habit.id}'),
              onCheckIn: () =>
                  ref.read(habitsProvider.notifier).toggleToday(item.habit.id),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.sm),
          const _Footer(),
        ],
      ],
    );
  }
}

/// Data, frase do app e o botão de criar hábito.
class _Header extends StatelessWidget {
  const _Header({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${weekdayLabel(today)}, ${dayLabel(today)}'.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(color: secondary),
              ),
              const SizedBox(height: AppSpacing.xs),
              Semantics(
                header: true,
                child: Text(
                  'Um dia de cada vez.',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Pequenos passos. Mudanças de verdade.',
                style: theme.textTheme.bodyMedium?.copyWith(color: secondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        IconButton.filled(
          tooltip: 'Novo hábito',
          onPressed: () => context.go('/habit/new'),
          icon: const Icon(Icons.add_rounded),
          style: IconButton.styleFrom(fixedSize: const Size.square(48)),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text('Seus hábitos', style: theme.textTheme.titleMedium),
          ),
        ),
        Text(
          '$count para hoje',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.eco_rounded, size: 16, color: theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.xs),
        Text(
          'Constância vale mais que perfeição.',
          style: theme.textTheme.bodySmall?.copyWith(color: color),
        ),
      ],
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

/// Lista vazia (US04): mensagem e um botão para criar o primeiro hábito.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Icon(
            Icons.self_improvement,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Nenhum hábito ainda',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Pequenos passos todos os dias. Crie seu primeiro hábito.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: () => context.go('/habit/new'),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Criar primeiro hábito'),
          ),
        ],
      ),
    );
  }
}
