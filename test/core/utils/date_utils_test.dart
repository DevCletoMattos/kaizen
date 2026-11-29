import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/core/utils/date_utils.dart';

void main() {
  group('toDateKey', () {
    test('formata com zeros à esquerda e ignora o horário', () {
      expect(toDateKey(DateTime(2026, 3, 5, 23, 59)), '2026-03-05');
    });
  });

  group('fromDateKey', () {
    test('ida e volta mantém a mesma data', () {
      expect(toDateKey(fromDateKey('2028-02-29')), '2028-02-29');
    });

    test('rejeita formato inválido', () {
      expect(() => fromDateKey('5/3/2026'), throwsFormatException);
    });

    test('rejeita data que não existe', () {
      expect(() => fromDateKey('2026-02-30'), throwsFormatException);
    });
  });
}
