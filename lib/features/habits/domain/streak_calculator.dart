/// Regras de sequência (streak). Fonte da verdade: PROJECT_CONTEXT.md.
///
/// As funções recebem "hoje" como parâmetro em vez de usar `DateTime.now()`,
/// para que os testes não dependam do dia em que rodam.
library;

import '../../../core/utils/date_utils.dart';

/// Dias consecutivos com check-in terminando hoje.
///
/// Se hoje ainda não teve check-in, a sequência termina ontem, porque o dia
/// ainda não acabou. Se não houve check-in nem hoje nem ontem, retorna 0.
int currentStreak(Iterable<String> checkIns, {required DateTime today}) {
  final days = _validDays(checkIns, today: today);
  final todayDay = dayOf(today);

  var cursor = days.contains(todayDay)
      ? todayDay
      : todayDay.subtract(const Duration(days: 1));

  var streak = 0;
  while (days.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

/// A maior sequência de dias consecutivos no histórico.
int bestStreak(Iterable<String> checkIns, {required DateTime today}) {
  final days = _validDays(checkIns, today: today).toList()..sort();

  var best = 0;
  var run = 0;
  DateTime? previous;
  for (final day in days) {
    final isNextDay = previous != null && day.difference(previous).inDays == 1;
    run = isNextDay ? run + 1 : 1;
    if (run > best) best = run;
    previous = day;
  }
  return best;
}

/// Converte as chaves em dias, descartando datas inválidas e futuras.
Set<DateTime> _validDays(Iterable<String> checkIns, {required DateTime today}) {
  final todayDay = dayOf(today);
  final days = <DateTime>{};
  for (final key in checkIns) {
    try {
      final day = fromDateKey(key);
      if (!day.isAfter(todayDay)) days.add(day);
    } on FormatException {
      // Dado corrompido no banco: ignora em vez de quebrar a tela.
    }
  }
  return days;
}
