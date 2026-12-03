import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/today_progress.dart';

/// Card "Seu ritmo de hoje": quantos hábitos já foram feitos hoje.
class TodayProgressCard extends StatelessWidget {
  const TodayProgressCard({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onPrimary = theme.colorScheme.onPrimary;
    final percent = progressPercent(done, total);

    return Card(
      color: theme.colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'SEU RITMO DE HOJE',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: onPrimary,
                    ),
                  ),
                ),
                Text(
                  '$percent%',
                  style: theme.textTheme.labelLarge?.copyWith(color: onPrimary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              total == 1
                  ? '$done de 1 hábito feito'
                  : '$done de $total hábitos feitos',
              style: theme.textTheme.titleLarge?.copyWith(color: onPrimary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              todayProgressMessage(done, total),
              style: theme.textTheme.bodyMedium?.copyWith(color: onPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 6,
                color: onPrimary,
                backgroundColor: onPrimary.withValues(alpha: 0.25),
                semanticsLabel: 'Progresso de hoje',
                semanticsValue: '$percent%',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
