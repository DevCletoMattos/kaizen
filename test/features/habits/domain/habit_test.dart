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

  group('Habit.fromMap e toMap', () {
    final row = <String, Object?>{
      'id': 7,
      'name': 'Ler',
      'icon': 'book',
      'color': 'blue',
      'reminder_time': '08:30',
      'created_at': '2026-03-10T09:15:00.000',
    };

    test('lê todos os campos de uma linha do banco', () {
      final habit = Habit.fromMap(row);

      expect(habit.id, 7);
      expect(habit.name, 'Ler');
      expect(habit.icon, 'book');
      expect(habit.color, 'blue');
      expect(habit.reminderTime, '08:30');
      expect(habit.createdAt, DateTime(2026, 3, 10, 9, 15));
    });

    test('ida e volta mantém os valores, sem o id', () {
      final map = Habit.fromMap(row).toMap();

      expect(map, {...row}..remove('id'));
    });

    test('ícone e cor desconhecidos caem no padrão', () {
      final habit = Habit.fromMap({...row, 'icon': 'rocket', 'color': 'gold'});

      expect(habit.icon, defaultHabitIcon);
      expect(habit.color, defaultHabitColor);
    });
  });

  test('copyWith troca só o que foi pedido', () {
    final habit = Habit(
      id: 7,
      name: 'Ler',
      icon: 'book',
      color: 'blue',
      reminderTime: '08:30',
      createdAt: DateTime(2026, 3, 10),
    );

    final copy = habit.copyWith(name: 'Ler 10 páginas', color: 'pink');

    expect(copy.toMap(), {
      ...habit.toMap(),
      'name': 'Ler 10 páginas',
      'color': 'pink',
    });
    expect(copy.id, 7);
  });
}
