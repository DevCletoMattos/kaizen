/// Textos de data em português para a interface.
///
/// O app tem um idioma só (ver docs/REQUIREMENTS.md), então uma lista fixa
/// basta e evita adicionar o pacote `intl` só para isso.
library;

const _monthNames = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

/// Ex.: `Março de 2026`.
String monthLabel(DateTime date) {
  final name = _monthNames[date.month - 1];
  return '${name[0].toUpperCase()}${name.substring(1)} de ${date.year}';
}

/// Ex.: `9 de março`.
String dayLabel(DateTime date) =>
    '${date.day} de ${_monthNames[date.month - 1]}';

/// Ex.: `1 de março de 2026`.
String fullDateLabel(DateTime date) => '${dayLabel(date)} de ${date.year}';

/// Ex.: `1 dia`, `7 dias`.
String daysLabel(int days) => days == 1 ? '1 dia' : '$days dias';
