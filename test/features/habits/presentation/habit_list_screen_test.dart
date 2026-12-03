import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/app.dart';
import 'package:kaizen/core/utils/clock.dart';
import 'package:kaizen/features/habits/data/habit_repository.dart';
import 'package:kaizen/features/habits/domain/habit.dart';
import 'package:kaizen/features/habits/presentation/habit_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockHabitRepository extends Mock implements HabitRepository {}

final today = DateTime(2026, 3, 10, 9);

Habit habitNamed(int id, String name) => Habit(
  id: id,
  name: name,
  icon: 'book',
  color: 'blue',
  createdAt: DateTime(2026, 3, 1),
);

void main() {
  late MockHabitRepository repository;
  late List<Habit> habits;
  late Map<int, Set<String>> checkIns;

  setUp(() {
    // O mock guarda o estado em memória, como um banco de mentira.
    repository = MockHabitRepository();
    habits = [];
    checkIns = {};
    when(() => repository.getAll()).thenAnswer((_) async => [...habits]);
    when(() => repository.getAllCheckIns()).thenAnswer((_) async => checkIns);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repository),
          clockProvider.overrideWithValue(() => today),
        ],
        child: const KaizenApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lista vazia mostra mensagem e botão de criar', (tester) async {
    await pumpApp(tester);

    expect(find.text('Nenhum hábito ainda'), findsOneWidget);
    expect(find.text('Criar primeiro hábito'), findsOneWidget);
  });

  testWidgets('mostra os hábitos salvos com a sequência atual', (tester) async {
    habits = [habitNamed(1, 'Ler'), habitNamed(2, 'Caminhar')];
    checkIns = {
      1: {'2026-03-08', '2026-03-09'},
    };

    await pumpApp(tester);

    expect(find.text('Ler'), findsOneWidget);
    expect(find.text('2 dias de constância'), findsOneWidget);
    expect(find.text('Caminhar'), findsOneWidget);
    expect(find.text('Comece hoje'), findsOneWidget);
  });

  testWidgets('tocar no check-in salva o dia de hoje e mostra feito', (
    tester,
  ) async {
    habits = [habitNamed(1, 'Ler')];
    when(() => repository.toggleCheckIn(1, '2026-03-10')).thenAnswer((_) async {
      checkIns = {
        1: {'2026-03-10'},
      };
      return true;
    });
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('checkin-button-1')));
    await tester.pumpAndSettle();

    verify(() => repository.toggleCheckIn(1, '2026-03-10')).called(1);
    expect(find.byTooltip('Desmarcar Ler de hoje'), findsOneWidget);
    expect(find.text('1 dia de constância'), findsOneWidget);
  });

  testWidgets('cabeçalho mostra a data de hoje', (tester) async {
    await pumpApp(tester);

    expect(find.text('TERÇA, 10 DE MARÇO'), findsOneWidget);
  });

  testWidgets('card de progresso conta os hábitos feitos hoje', (tester) async {
    habits = [habitNamed(1, 'Ler'), habitNamed(2, 'Caminhar')];
    checkIns = {
      1: {'2026-03-10'},
    };

    await pumpApp(tester);

    expect(find.text('1 de 2 hábitos feitos'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('2 para hoje'), findsOneWidget);
  });

  testWidgets('semana marca os dias com algum hábito feito', (tester) async {
    habits = [habitNamed(1, 'Ler'), habitNamed(2, 'Caminhar')];
    // O dia 8 é domingo da semana passada: fica fora da faixa.
    checkIns = {
      1: {'2026-03-08', '2026-03-09'},
      2: {'2026-03-10'},
    };

    await pumpApp(tester);

    expect(find.byKey(const Key('week-2026-03-08')), findsNothing);
    expect(
      find.bySemanticsLabel('segunda, 9 de março, com hábito feito'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('terça, 10 de março, hoje, com hábito feito'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('quarta, 11 de março, sem hábito feito'),
      findsOneWidget,
    );
  });

  testWidgets('botão de criar abre o formulário', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Novo hábito'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Novo hábito'), findsOneWidget);
  });

  testWidgets('formulário não salva com nome vazio', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Novo hábito'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvar'));
    await tester.pump();

    expect(find.text('Dê um nome ao hábito'), findsOneWidget);
  });

  testWidgets('formulário com nome válido cria o hábito e volta para a lista', (
    tester,
  ) async {
    when(
      () => repository.create(
        name: 'Ler',
        icon: defaultHabitIcon,
        color: defaultHabitColor,
        createdAt: today,
      ),
    ).thenAnswer((_) async {
      final habit = habitNamed(1, 'Ler');
      habits = [habit];
      return habit;
    });
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Novo hábito'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '  Ler  ');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    verify(
      () => repository.create(
        name: 'Ler',
        icon: defaultHabitIcon,
        color: defaultHabitColor,
        createdAt: today,
      ),
    ).called(1);
    expect(find.text('Um dia de cada vez.'), findsOneWidget);
    expect(find.text('Ler'), findsOneWidget);
  });
}
