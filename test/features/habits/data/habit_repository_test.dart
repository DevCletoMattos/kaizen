import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/features/habits/data/database.dart';
import 'package:kaizen/features/habits/data/habit_repository.dart';
import 'package:kaizen/features/habits/domain/habit.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late HabitRepository repository;
  final createdAt = DateTime(2026, 3, 10, 9);

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    // SQLite real, em memória, com o mesmo esquema do app.
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: databaseOptions(singleInstance: false),
    );
    repository = HabitRepository(db);
  });

  tearDown(() => db.close());

  test('cria um hábito com ícone e cor padrão', () async {
    final habit = await repository.create(name: 'Ler', createdAt: createdAt);

    expect(habit.id, greaterThan(0));
    expect(habit.icon, defaultHabitIcon);
    expect(habit.color, defaultHabitColor);
    expect((await repository.getById(habit.id))?.name, 'Ler');
  });

  test('lista os hábitos na ordem em que foram criados', () async {
    await repository.create(name: 'Ler', createdAt: createdAt);
    await repository.create(name: 'Caminhar', createdAt: createdAt);

    final names = (await repository.getAll()).map((h) => h.name);

    expect(names, ['Ler', 'Caminhar']);
  });

  test('edita um hábito', () async {
    final habit = await repository.create(name: 'Ler', createdAt: createdAt);

    await repository.update(
      Habit(
        id: habit.id,
        name: 'Ler 10 páginas',
        icon: 'book',
        color: 'blue',
        reminderTime: '08:00',
        createdAt: habit.createdAt,
      ),
    );

    final updated = await repository.getById(habit.id);
    expect(updated?.name, 'Ler 10 páginas');
    expect(updated?.icon, 'book');
    expect(updated?.color, 'blue');
    expect(updated?.reminderTime, '08:00');
  });

  test(
    'toggleCheckIn duas vezes no mesmo dia volta ao estado inicial',
    () async {
      final habit = await repository.create(name: 'Ler', createdAt: createdAt);

      expect(await repository.toggleCheckIn(habit.id, '2026-03-10'), isTrue);
      expect(await repository.getAllCheckIns(), {
        habit.id: {'2026-03-10'},
      });

      expect(await repository.toggleCheckIn(habit.id, '2026-03-10'), isFalse);
      expect(await repository.getAllCheckIns(), isEmpty);
    },
  );

  test('agrupa os check-ins por hábito', () async {
    final read = await repository.create(name: 'Ler', createdAt: createdAt);
    final walk = await repository.create(name: 'Andar', createdAt: createdAt);

    await repository.toggleCheckIn(read.id, '2026-03-09');
    await repository.toggleCheckIn(read.id, '2026-03-10');
    await repository.toggleCheckIn(walk.id, '2026-03-10');

    expect(await repository.getAllCheckIns(), {
      read.id: {'2026-03-09', '2026-03-10'},
      walk.id: {'2026-03-10'},
    });
  });

  test('getCheckIns devolve só os dias do hábito pedido', () async {
    final read = await repository.create(name: 'Ler', createdAt: createdAt);
    final walk = await repository.create(name: 'Andar', createdAt: createdAt);
    await repository.toggleCheckIn(read.id, '2026-03-09');
    await repository.toggleCheckIn(walk.id, '2026-03-10');

    expect(await repository.getCheckIns(read.id), {'2026-03-09'});
    expect(await repository.getCheckIns(999), isEmpty);
  });

  test('excluir um hábito apaga os check-ins dele', () async {
    final habit = await repository.create(name: 'Ler', createdAt: createdAt);
    await repository.toggleCheckIn(habit.id, '2026-03-10');

    await repository.delete(habit.id);

    expect(await repository.getById(habit.id), isNull);
    // Só funciona com PRAGMA foreign_keys = ON.
    expect(await db.query('check_ins'), isEmpty);
  });
}
