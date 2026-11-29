/// Conversões entre [DateTime] e a chave de dia `YYYY-MM-DD`.
///
/// Check-ins são dias do calendário local, nunca horários
/// (ver ADR-004 em docs/ARCHITECTURE.md). Toda conversão passa por aqui.
library;

/// Converte uma data local na chave `YYYY-MM-DD`, ignorando o horário.
String toDateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Converte uma chave `YYYY-MM-DD` em um dia (meia-noite, UTC).
///
/// Usar UTC deixa a conta de dias imune ao horário de verão.
/// Lança [FormatException] se a chave for inválida.
DateTime fromDateKey(String key) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(key);
  if (match == null) throw FormatException('Data inválida: $key');
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime.utc(year, month, day);
  if (date.month != month || date.day != day) {
    throw FormatException('Data inválida: $key');
  }
  return date;
}

/// O dia de [date] em UTC, sem horário, para fazer contas de dias.
DateTime dayOf(DateTime date) => DateTime.utc(date.year, date.month, date.day);
