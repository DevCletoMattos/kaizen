/// Contas do calendário mensal da tela de detalhe (US10).
///
/// Dart puro, como o resto de `domain/`, para testar sem Flutter.
library;

import '../../../core/utils/date_utils.dart';

/// Os dias de um mês arrumados para uma grade de 7 colunas que começa na
/// segunda-feira.
///
/// As posições antes do dia 1 são `null`, para o dia 1 cair na coluna do
/// dia da semana certo. Os dias vêm em UTC, como em [dayOf].
List<DateTime?> monthGrid(int year, int month) {
  final first = DateTime.utc(year, month);
  // O dia 0 do mês seguinte é o último dia deste mês.
  final daysInMonth = DateTime.utc(year, month + 1, 0).day;
  final emptyBefore = first.weekday - DateTime.monday;
  return [
    for (var i = 0; i < emptyBefore; i++) null,
    for (var day = 1; day <= daysInMonth; day++) DateTime.utc(year, month, day),
  ];
}

/// Quantos check-ins caem no mês [month] de [year].
///
/// Chaves inválidas são ignoradas, como no cálculo da sequência.
int checkInsInMonth(Iterable<String> checkIns, int year, int month) {
  var count = 0;
  for (final key in checkIns) {
    try {
      final day = fromDateKey(key);
      if (day.year == year && day.month == month) count++;
    } on FormatException {
      // Dado corrompido no banco: ignora em vez de quebrar a tela.
    }
  }
  return count;
}

/// Se [day] é depois de [today], comparando só o dia do calendário.
bool isFutureDay(DateTime day, {required DateTime today}) =>
    dayOf(day).isAfter(dayOf(today));
