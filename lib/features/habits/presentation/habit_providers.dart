import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/date_utils.dart';
import '../data/habit_repository.dart';
import '../domain/habit.dart';
import '../domain/streak_calculator.dart';

/// O banco aberto no `main()`. Não tem valor padrão: o `main()` (ou o teste)
/// precisa entregar o banco com `overrideWithValue`.
final databaseProvider = Provider<Database>(
  (ref) => throw UnimplementedError('Abra o banco no main() e faça o override'),
);

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => HabitRepository(ref.watch(databaseProvider)),
);

/// Um hábito como a lista mostra: com o estado de hoje e a sequência atual.
class HabitListItem {
  const HabitListItem({
    required this.habit,
    required this.doneToday,
    required this.streak,
  });

  final Habit habit;
  final bool doneToday;
  final int streak;
}

/// Lista de hábitos da tela inicial e as ações que mudam essa lista.
final habitsProvider =
    AsyncNotifierProvider<HabitsNotifier, List<HabitListItem>>(
      HabitsNotifier.new,
    );

class HabitsNotifier extends AsyncNotifier<List<HabitListItem>> {
  @override
  Future<List<HabitListItem>> build() {
    ref.watch(habitRepositoryProvider);
    return _load();
  }

  /// Marca ou desmarca o check-in de hoje (US05 e US06).
  Future<void> toggleToday(int habitId) async {
    final today = toDateKey(ref.read(clockProvider)());
    await _repository.toggleCheckIn(habitId, today);
    await _reload();
  }

  /// Cria um hábito com ícone e cor padrão (US01).
  Future<void> create(String name) async {
    await _repository.create(
      name: name.trim(),
      createdAt: ref.read(clockProvider)(),
    );
    await _reload();
  }

  HabitRepository get _repository => ref.read(habitRepositoryProvider);

  /// Busca de novo sem passar pelo estado de carregando, para a lista não
  /// piscar a cada toque.
  Future<void> _reload() async {
    final items = await _load();
    if (ref.mounted) state = AsyncData(items);
  }

  Future<List<HabitListItem>> _load() async {
    final now = ref.read(clockProvider)();
    final todayKey = toDateKey(now);
    final habits = await _repository.getAll();
    final checkIns = await _repository.getAllCheckIns();
    return [
      for (final habit in habits)
        HabitListItem(
          habit: habit,
          doneToday: checkIns[habit.id]?.contains(todayKey) ?? false,
          streak: currentStreak(checkIns[habit.id] ?? const {}, today: now),
        ),
    ];
  }
}
