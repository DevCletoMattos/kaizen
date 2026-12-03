import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/date_utils.dart';
import '../data/habit_repository.dart';
import '../domain/habit.dart';
import '../domain/month_calendar.dart';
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
    this.checkIns = const {},
  });

  final Habit habit;
  final bool doneToday;
  final int streak;

  /// Dias com check-in (`YYYY-MM-DD`), para a faixa da semana.
  final Set<String> checkIns;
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
    await reload();
  }

  /// Cria um hábito com nome, ícone e cor (US01).
  Future<void> create({
    required String name,
    required String icon,
    required String color,
  }) async {
    await _repository.create(
      name: name.trim(),
      icon: icon,
      color: color,
      createdAt: ref.read(clockProvider)(),
    );
    await reload();
  }

  /// Salva nome, ícone e cor de um hábito que já existe (US02).
  ///
  /// O nome não é `update` porque o `AsyncNotifier` já tem um método com
  /// esse nome.
  Future<void> edit(
    Habit habit, {
    required String name,
    required String icon,
    required String color,
  }) async {
    await _repository.update(
      habit.copyWith(name: name.trim(), icon: icon, color: color),
    );
    // A tela de detalhe fica embaixo do formulário: lê o hábito de novo.
    ref.invalidate(habitDetailProvider(habit.id));
    await reload();
  }

  /// Exclui um hábito e seus check-ins (US03).
  Future<void> delete(int habitId) async {
    await _repository.delete(habitId);
    await reload();
  }

  HabitRepository get _repository => ref.read(habitRepositoryProvider);

  /// Busca de novo sem passar pelo estado de carregando, para a lista não
  /// piscar a cada toque.
  Future<void> reload() async {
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
          checkIns: checkIns[habit.id] ?? const {},
        ),
    ];
  }
}

/// Um hábito como a tela de detalhe mostra: com todos os check-ins e as
/// duas sequências já calculadas.
class HabitDetail {
  const HabitDetail({
    required this.habit,
    required this.checkIns,
    required this.currentStreak,
    required this.bestStreak,
  });

  final Habit habit;
  final Set<String> checkIns;
  final int currentStreak;
  final int bestStreak;
}

/// Detalhe de um hábito pelo id. `null` se o hábito não existe mais.
///
/// `family` cria um estado para cada id. `autoDispose` descarta o estado ao
/// sair da tela, então os dados são lidos de novo a cada vez que ela abre.
final habitDetailProvider = AsyncNotifierProvider.autoDispose
    .family<HabitDetailNotifier, HabitDetail?, int>(HabitDetailNotifier.new);

class HabitDetailNotifier extends AsyncNotifier<HabitDetail?> {
  HabitDetailNotifier(this.habitId);

  final int habitId;

  @override
  Future<HabitDetail?> build() {
    ref.watch(habitRepositoryProvider);
    return _load();
  }

  /// Marca ou desmarca um dia no calendário (US07). Dias futuros são
  /// ignorados.
  Future<void> toggleDay(DateTime day) async {
    final today = ref.read(clockProvider)();
    if (isFutureDay(day, today: today)) return;

    await _repository.toggleCheckIn(habitId, toDateKey(day));
    final detail = await _load();
    if (ref.mounted) state = AsyncData(detail);
    // A lista mostra o check-in de hoje e a sequência: atualiza também.
    await ref.read(habitsProvider.notifier).reload();
  }

  HabitRepository get _repository => ref.read(habitRepositoryProvider);

  Future<HabitDetail?> _load() async {
    final habit = await _repository.getById(habitId);
    if (habit == null) return null;
    final checkIns = await _repository.getCheckIns(habitId);
    final today = ref.read(clockProvider)();
    return HabitDetail(
      habit: habit,
      checkIns: checkIns,
      currentStreak: currentStreak(checkIns, today: today),
      bestStreak: bestStreak(checkIns, today: today),
    );
  }
}
