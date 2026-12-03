import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/date_labels.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/month_calendar.dart';

/// Calendário de um mês com os dias feitos (ver `MonthCalendar` em
/// docs/DESIGN_SYSTEM.md).
///
/// Dia feito: círculo preenchido com a cor do hábito. Hoje: borda.
/// Dia futuro: apagado e sem toque. As setas trocam de mês, do mês em que o
/// hábito foi criado até o mês atual.
class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    required this.checkIns,
    required this.today,
    required this.firstDay,
    required this.color,
    required this.onDayTap,
  });

  /// Dias feitos, no formato `YYYY-MM-DD`.
  final Set<String> checkIns;
  final DateTime today;

  /// O dia mais antigo que pode ser mostrado (a criação do hábito).
  final DateTime firstDay;
  final Color color;
  final ValueChanged<DateTime> onDayTap;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  /// O mês visível. Começa no mês de hoje.
  late DateTime _month = DateTime.utc(widget.today.year, widget.today.month);

  bool get _canGoBack =>
      _month.isAfter(DateTime.utc(widget.firstDay.year, widget.firstDay.month));

  bool get _canGoForward =>
      _month.isBefore(DateTime.utc(widget.today.year, widget.today.month));

  void _changeMonth(int delta) {
    setState(() => _month = DateTime.utc(_month.year, _month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final todayKey = toDateKey(widget.today);
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: _canGoBack ? () => _changeMonth(-1) : null,
              tooltip: 'Mês anterior',
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                monthLabel(_month),
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
            IconButton(
              onPressed: _canGoForward ? () => _changeMonth(1) : null,
              tooltip: 'Próximo mês',
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        const _WeekdayHeader(),
        const SizedBox(height: AppSpacing.xs),
        GridView.count(
          crossAxisCount: DateTime.daysPerWeek,
          shrinkWrap: true,
          // Quem rola é a tela, não a grade.
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final day in monthGrid(_month.year, _month.month))
              if (day == null)
                const SizedBox.shrink()
              else
                _DayCell(
                  key: Key('day-${toDateKey(day)}'),
                  day: day,
                  done: widget.checkIns.contains(toDateKey(day)),
                  isToday: toDateKey(day) == todayKey,
                  isFuture: isFutureDay(day, today: widget.today),
                  color: widget.color,
                  onTap: () => widget.onDayTap(day),
                ),
          ],
        ),
      ],
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader();

  static const _initials = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Cada dia já diz a própria data para o leitor de tela; as iniciais
    // repetidas (S, Q) só atrapalhariam.
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final initial in _initials)
            Expanded(
              child: Text(
                initial,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.day,
    required this.done,
    required this.isToday,
    required this.isFuture,
    required this.color,
    required this.onTap,
  });

  final DateTime day;
  final bool done;
  final bool isToday;
  final bool isFuture;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textColor = done
        ? scheme.surface
        : isFuture
        ? scheme.onSurface.withValues(alpha: 0.38)
        : scheme.onSurface;

    final state = done ? 'feito' : 'não feito';
    final hint = isFuture ? 'dia futuro' : 'toque para marcar ou desmarcar';
    return Semantics(
      button: !isFuture,
      label: '${dayLabel(day)}, $state, $hint',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs / 2),
        child: Ink(
          decoration: ShapeDecoration(
            shape: CircleBorder(
              side: isToday && !done
                  ? BorderSide(color: color, width: 2)
                  : BorderSide.none,
            ),
            color: done ? color : null,
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: isFuture ? null : onTap,
            child: Center(
              child: Text(
                '${day.day}',
                style: theme.textTheme.labelSmall?.copyWith(color: textColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
