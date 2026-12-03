import 'package:sqflite/sqflite.dart';

import '../domain/habit.dart';

/// Acesso aos hábitos e check-ins salvos no SQLite.
///
/// Todas as consultas usam `?` e `whereArgs`, nunca texto concatenado
/// (ver docs/SECURITY_GUIDELINES.md).
class HabitRepository {
  HabitRepository(this._db);

  final Database _db;

  static const _habits = 'habits';
  static const _checkIns = 'check_ins';

  /// Todos os hábitos, na ordem em que foram criados.
  Future<List<Habit>> getAll() async {
    final rows = await _db.query(_habits, orderBy: 'id');
    return rows.map(Habit.fromMap).toList();
  }

  Future<Habit?> getById(int id) async {
    final rows = await _db.query(_habits, where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Habit.fromMap(rows.first);
  }

  /// Salva um hábito novo e o devolve com o `id` gerado pelo banco.
  Future<Habit> create({
    required String name,
    required DateTime createdAt,
    String icon = defaultHabitIcon,
    String color = defaultHabitColor,
    String? reminderTime,
  }) async {
    final values = {
      'name': name,
      'icon': icon,
      'color': color,
      'reminder_time': reminderTime,
      'created_at': createdAt.toIso8601String(),
    };
    final id = await _db.insert(_habits, values);
    return Habit.fromMap({...values, 'id': id});
  }

  Future<void> update(Habit habit) async {
    await _db.update(
      _habits,
      habit.toMap(),
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  /// Exclui o hábito. Os check-ins saem junto, pelo `ON DELETE CASCADE`.
  Future<void> delete(int id) async {
    await _db.delete(_habits, where: 'id = ?', whereArgs: [id]);
  }

  /// Marca ou desmarca o dia [date] (`YYYY-MM-DD`).
  ///
  /// Retorna `true` se o dia ficou marcado e `false` se foi desmarcado.
  Future<bool> toggleCheckIn(int habitId, String date) {
    return _db.transaction((txn) async {
      final removed = await txn.delete(
        _checkIns,
        where: 'habit_id = ? AND date = ?',
        whereArgs: [habitId, date],
      );
      if (removed > 0) return false;
      await txn.insert(_checkIns, {'habit_id': habitId, 'date': date});
      return true;
    });
  }

  /// Os dias com check-in de um hábito (`YYYY-MM-DD`).
  Future<Set<String>> getCheckIns(int habitId) async {
    final rows = await _db.query(
      _checkIns,
      columns: ['date'],
      where: 'habit_id = ?',
      whereArgs: [habitId],
    );
    return {for (final row in rows) row['date']! as String};
  }

  /// Os dias com check-in de cada hábito, agrupados pelo id do hábito.
  Future<Map<int, Set<String>>> getAllCheckIns() async {
    final rows = await _db.query(_checkIns);
    final result = <int, Set<String>>{};
    for (final row in rows) {
      final habitId = row['habit_id']! as int;
      result.putIfAbsent(habitId, () => {}).add(row['date']! as String);
    }
    return result;
  }
}
