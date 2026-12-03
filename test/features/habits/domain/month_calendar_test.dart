import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/features/habits/domain/month_calendar.dart';

void main() {
  group('monthGrid', () {
    test('mês que começa no domingo tem 6 espaços antes do dia 1', () {
      // 1º de março de 2026 é um domingo.
      final grid = monthGrid(2026, 3);

      expect(grid.take(6), everyElement(isNull));
      expect(grid[6], DateTime.utc(2026, 3, 1));
      expect(grid.length, 6 + 31);
    });

    test('mês que começa na segunda não tem espaço antes', () {
      // 1º de junho de 2026 é uma segunda.
      final grid = monthGrid(2026, 6);

      expect(grid.first, DateTime.utc(2026, 6, 1));
      expect(grid.last, DateTime.utc(2026, 6, 30));
    });

    test('mês que começa na terça tem 1 espaço', () {
      // 1º de dezembro de 2026 é uma terça.
      final grid = monthGrid(2026, 12);

      expect(grid.first, isNull);
      expect(grid[1], DateTime.utc(2026, 12, 1));
    });

    test('fevereiro de ano bissexto tem 29 dias', () {
      final days = monthGrid(2028, 2).whereType<DateTime>();

      expect(days.length, 29);
    });
  });

  group('checkInsInMonth', () {
    test('conta só os dias do mês pedido', () {
      final checkIns = {'2026-02-28', '2026-03-01', '2026-03-10', '2025-03-05'};

      expect(checkInsInMonth(checkIns, 2026, 3), 2);
    });

    test('ignora chaves inválidas', () {
      expect(checkInsInMonth({'2026-03-01', 'lixo'}, 2026, 3), 1);
    });
  });

  group('isFutureDay', () {
    final today = DateTime(2026, 3, 10, 23, 59);

    test('hoje não é futuro, mesmo com horário diferente', () {
      expect(isFutureDay(DateTime.utc(2026, 3, 10), today: today), isFalse);
    });

    test('amanhã é futuro', () {
      expect(isFutureDay(DateTime.utc(2026, 3, 11), today: today), isTrue);
    });
  });
}
