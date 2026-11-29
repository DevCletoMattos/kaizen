import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/features/habits/domain/streak_calculator.dart';

// Casos de docs/TEST_STRATEGY.md, seção 1.
void main() {
  final today = DateTime(2026, 3, 10);

  group('currentStreak', () {
    test('1. sem check-ins é 0', () {
      expect(currentStreak({}, today: today), 0);
    });

    test('2. só hoje é 1', () {
      expect(currentStreak({'2026-03-10'}, today: today), 1);
    });

    test('3. hoje e ontem é 2', () {
      expect(currentStreak({'2026-03-09', '2026-03-10'}, today: today), 2);
    });

    test('4. não zera se hoje ainda não teve check-in', () {
      expect(currentStreak({'2026-03-08', '2026-03-09'}, today: today), 2);
    });

    test('5. último check-in anteontem é 0', () {
      expect(currentStreak({'2026-03-07', '2026-03-08'}, today: today), 0);
    });

    test('6. conta só a sequência que termina hoje', () {
      final checkIns = {
        '2026-03-03', '2026-03-04', '2026-03-05', // 3 dias
        '2026-03-09', '2026-03-10', // 2 dias até hoje
      };
      expect(currentStreak(checkIns, today: today), 2);
    });

    test('7. virada de mês é consecutiva', () {
      expect(
        currentStreak({
          '2026-01-31',
          '2026-02-01',
        }, today: DateTime(2026, 2, 1)),
        2,
      );
    });

    test('8. virada de ano é consecutiva', () {
      expect(
        currentStreak({
          '2026-12-31',
          '2027-01-01',
        }, today: DateTime(2027, 1, 1)),
        2,
      );
    });

    test('9. ano bissexto é consecutivo', () {
      expect(
        currentStreak({
          '2028-02-28',
          '2028-02-29',
          '2028-03-01',
        }, today: DateTime(2028, 3, 1)),
        3,
      );
    });

    test('10. ordem da entrada não importa', () {
      expect(
        currentStreak(['2026-03-10', '2026-03-08', '2026-03-09'], today: today),
        3,
      );
    });

    test('11. ignora datas futuras e inválidas', () {
      expect(
        currentStreak({'2026-03-10', '2026-03-11', 'lixo'}, today: today),
        1,
      );
    });

    test('12. troca de horário de verão não quebra a sequência', () {
      // Fim do horário de verão nos EUA em 2026: 1º de novembro.
      expect(
        currentStreak({
          '2026-10-31',
          '2026-11-01',
          '2026-11-02',
        }, today: DateTime(2026, 11, 2, 23, 30)),
        3,
      );
    });
  });

  group('bestStreak', () {
    test('sem check-ins é 0', () {
      expect(bestStreak({}, today: today), 0);
    });

    test('6. maior sequência do histórico, mesmo que já tenha acabado', () {
      final checkIns = {
        '2026-03-03',
        '2026-03-04',
        '2026-03-05',
        '2026-03-09',
        '2026-03-10',
      };
      expect(bestStreak(checkIns, today: today), 3);
    });

    test('ignora datas futuras', () {
      expect(
        bestStreak({'2026-03-10', '2026-03-11', '2026-03-12'}, today: today),
        1,
      );
    });
  });
}
