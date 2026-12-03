/// Regras da tela Hoje: a semana da faixa e o progresso do dia.
library;

/// Os 7 dias da semana de [today], de segunda a domingo.
///
/// Usa o construtor `DateTime(ano, mês, dia)` em vez de somar `Duration`:
/// assim a troca de horário de verão nunca pula ou repete um dia.
List<DateTime> weekOf(DateTime today) {
  final monday = today.day - (today.weekday - DateTime.monday);
  return [
    for (var i = 0; i < DateTime.daysPerWeek; i++)
      DateTime(today.year, today.month, monday + i),
  ];
}

/// Porcentagem de hábitos feitos hoje, de 0 a 100. Sem hábitos, é 0.
int progressPercent(int done, int total) =>
    total == 0 ? 0 : (done * 100 / total).round();

/// Frase de incentivo do card "Seu ritmo de hoje".
String todayProgressMessage(int done, int total) {
  if (done == 0) return 'Comece com um pequeno passo.';
  if (done >= total) return 'Tudo feito hoje. Parabéns!';
  if (done * 2 == total) return 'Você já chegou à metade. Continue assim!';
  if (done * 2 > total) return 'Falta pouco. Continue assim!';
  return 'Bom começo. Um passo de cada vez.';
}
