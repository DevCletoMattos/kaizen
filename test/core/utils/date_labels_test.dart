import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/core/utils/date_labels.dart';

void main() {
  test('monthLabel escreve o mês com inicial maiúscula', () {
    expect(monthLabel(DateTime(2026, 3)), 'Março de 2026');
  });

  test('fullDateLabel escreve a data por extenso', () {
    expect(fullDateLabel(DateTime(2026, 12, 2)), '2 de dezembro de 2026');
  });

  test('dia da semana por extenso e abreviado', () {
    final wednesday = DateTime(2026, 12, 2);
    final saturday = DateTime(2026, 12, 5);

    expect(weekdayLabel(wednesday), 'quarta');
    expect(weekdayShortLabel(wednesday), 'QUA');
    expect(weekdayShortLabel(saturday), 'SÁB');
  });

  test('daysLabel usa singular só para 1', () {
    expect(daysLabel(0), '0 dias');
    expect(daysLabel(1), '1 dia');
    expect(daysLabel(7), '7 dias');
  });
}
