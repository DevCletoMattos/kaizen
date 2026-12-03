import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/features/habits/domain/today_progress.dart';

void main() {
  group('weekOf', () {
    test('vai de segunda a domingo da semana de hoje', () {
      // Quarta, 2 de dezembro de 2026: a semana começa em 30 de novembro.
      final week = weekOf(DateTime(2026, 12, 2, 15));

      expect(week.first, DateTime(2026, 11, 30));
      expect(week.last, DateTime(2026, 12, 6));
      expect(week, hasLength(7));
    });

    test('segunda e domingo ficam na própria semana', () {
      expect(weekOf(DateTime(2026, 11, 30)).first, DateTime(2026, 11, 30));
      expect(weekOf(DateTime(2026, 12, 6)).first, DateTime(2026, 11, 30));
    });

    test('atravessa a virada do ano', () {
      final week = weekOf(DateTime(2027, 1, 1)); // sexta

      expect(week.first, DateTime(2026, 12, 28));
      expect(week.last, DateTime(2027, 1, 3));
    });
  });

  test('progressPercent arredonda e aceita lista vazia', () {
    expect(progressPercent(2, 4), 50);
    expect(progressPercent(1, 3), 33);
    expect(progressPercent(2, 3), 67);
    expect(progressPercent(0, 0), 0);
  });

  test('todayProgressMessage muda com o progresso', () {
    expect(todayProgressMessage(0, 4), 'Comece com um pequeno passo.');
    expect(todayProgressMessage(1, 4), 'Bom começo. Um passo de cada vez.');
    expect(
      todayProgressMessage(2, 4),
      'Você já chegou à metade. Continue assim!',
    );
    expect(todayProgressMessage(3, 4), 'Falta pouco. Continue assim!');
    expect(todayProgressMessage(4, 4), 'Tudo feito hoje. Parabéns!');
  });
}
