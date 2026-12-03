import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/date_labels.dart';
import '../../../../core/utils/date_utils.dart';

/// Tamanho do círculo de cada dia.
const _daySize = 32.0;

/// Faixa da semana da tela Hoje, de segunda a domingo.
///
/// Dia com pelo menos um hábito feito: círculo preenchido. Hoje: borda.
/// Só mostra; marcar dias passados fica na tela de detalhe.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.days,
    required this.today,
    required this.activeDays,
  });

  final List<DateTime> days;
  final DateTime today;

  /// Dias (`YYYY-MM-DD`) com pelo menos um check-in.
  final Set<String> activeDays;

  @override
  Widget build(BuildContext context) {
    final todayKey = toDateKey(today);
    return Row(
      children: [
        for (final day in days)
          Expanded(
            child: _Day(
              key: Key('week-${toDateKey(day)}'),
              day: day,
              isToday: toDateKey(day) == todayKey,
              active: activeDays.contains(toDateKey(day)),
            ),
          ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    super.key,
    required this.day,
    required this.isToday,
    required this.active,
  });

  final DateTime day;
  final bool isToday;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = [
      '${weekdayLabel(day)}, ${dayLabel(day)}',
      if (isToday) 'hoje',
      active ? 'com hábito feito' : 'sem hábito feito',
    ].join(', ');

    // `container` dá a cada dia o seu nó: sem ele, os 7 rótulos se juntam
    // em um só e o leitor de tela lê a semana inteira de uma vez.
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: Column(
        children: [
          Text(
            weekdayShortLabel(day),
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            width: _daySize,
            height: _daySize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? scheme.primary : null,
              border: isToday
                  ? Border.all(color: scheme.primary, width: 2)
                  : null,
            ),
            child: Text(
              '${day.day}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: active ? scheme.onPrimary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.bold : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
