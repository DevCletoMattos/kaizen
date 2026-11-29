import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/features/habits/domain/habit.dart';

void main() {
  group('validateHabitName', () {
    test('mostra erro quando o nome está vazio', () {
      expect(validateHabitName(''), isNotNull);
      expect(validateHabitName('   '), isNotNull);
      expect(validateHabitName(null), isNotNull);
    });

    test('mostra erro quando passa de 40 caracteres', () {
      expect(validateHabitName('a' * 41), isNotNull);
    });

    test('aceita nome válido, ignorando espaços nas pontas', () {
      expect(validateHabitName('  Beber água  '), isNull);
      expect(validateHabitName('a' * 40), isNull);
    });
  });
}
