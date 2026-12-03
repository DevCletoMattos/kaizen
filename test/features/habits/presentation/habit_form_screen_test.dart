import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaizen/core/utils/clock.dart';
import 'package:kaizen/features/habits/data/habit_repository.dart';
import 'package:kaizen/features/habits/domain/habit.dart';
import 'package:kaizen/features/habits/presentation/habit_form_screen.dart';
import 'package:kaizen/features/habits/presentation/habit_providers.dart';
import 'package:kaizen/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockHabitRepository extends Mock implements HabitRepository {}

final today = DateTime(2026, 3, 10, 9);

void main() {
  late MockHabitRepository repository;

  setUpAll(() {
    // O mocktail precisa de um Habit qualquer para o `any()` de update.
    registerFallbackValue(
      Habit(id: 0, name: '', icon: '', color: '', createdAt: today),
    );
  });

  setUp(() {
    repository = MockHabitRepository();
    when(() => repository.getAll()).thenAnswer((_) async => []);
    when(() => repository.getAllCheckIns()).thenAnswer((_) async => {});
  });

  // A tela sem a splash na frente. Embaixo dela fica uma "lista" de mentira,
  // para onde o formulário volta depois de salvar. [location] `/new` cria;
  // `/edit` edita o hábito 1.
  Future<void> pumpForm(WidgetTester tester, {String location = '/new'}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repository),
          clockProvider.overrideWithValue(() => today),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: GoRouter(
            initialLocation: location,
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const Text('lista'),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const HabitFormScreen(),
                  ),
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) =>
                        const HabitFormScreen(habitId: 1),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Confere se a opção [key] está marcada como selecionada para o leitor
  /// de tela (é o mesmo estado que o visual usa).
  void expectSelected(WidgetTester tester, String key, bool selected) {
    expect(
      tester.getSemantics(find.byKey(Key(key))),
      isSemantics(isSelected: selected),
    );
  }

  testWidgets('começa com o ícone e a cor padrão selecionados', (tester) async {
    await pumpForm(tester);

    expectSelected(tester, 'icon-$defaultHabitIcon', true);
    expectSelected(tester, 'color-$defaultHabitColor', true);
    expectSelected(tester, 'icon-book', false);
  });

  testWidgets('tocar em um ícone e em uma cor troca a seleção', (tester) async {
    await pumpForm(tester);

    await tester.tap(find.byKey(const Key('icon-book')));
    await tester.tap(find.byKey(const Key('color-blue')));
    await tester.pump();

    expectSelected(tester, 'icon-book', true);
    expectSelected(tester, 'icon-$defaultHabitIcon', false);
    expectSelected(tester, 'color-blue', true);
    expectSelected(tester, 'color-$defaultHabitColor', false);
  });

  testWidgets('opções têm nome em português para o leitor de tela', (
    tester,
  ) async {
    await pumpForm(tester);

    expect(find.bySemanticsLabel('Leitura'), findsOneWidget);
    expect(find.bySemanticsLabel('Azul-petróleo'), findsOneWidget);
  });

  testWidgets('salva com o ícone e a cor escolhidos', (tester) async {
    when(
      () => repository.create(
        name: 'Ler',
        icon: 'book',
        color: 'blue',
        createdAt: today,
      ),
    ).thenAnswer(
      (_) async => Habit(
        id: 1,
        name: 'Ler',
        icon: 'book',
        color: 'blue',
        createdAt: today,
      ),
    );
    await pumpForm(tester);

    await tester.enterText(find.byType(TextFormField), 'Ler');
    await tester.tap(find.byKey(const Key('icon-book')));
    await tester.tap(find.byKey(const Key('color-blue')));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    verify(
      () => repository.create(
        name: 'Ler',
        icon: 'book',
        color: 'blue',
        createdAt: today,
      ),
    ).called(1);
    expect(find.text('lista'), findsOneWidget);
  });

  group('editar', () {
    final habit = Habit(
      id: 1,
      name: 'Ler',
      icon: 'book',
      color: 'blue',
      reminderTime: '20:30',
      createdAt: DateTime(2026, 3, 1),
    );

    setUp(() {
      when(() => repository.getById(1)).thenAnswer((_) async => habit);
      when(() => repository.getCheckIns(1)).thenAnswer((_) async => {});
      when(() => repository.update(any())).thenAnswer((_) async {});
    });

    testWidgets('começa com os valores do hábito', (tester) async {
      await pumpForm(tester, location: '/edit');

      expect(find.widgetWithText(AppBar, 'Editar hábito'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Ler'), findsOneWidget);
      expectSelected(tester, 'icon-book', true);
      expectSelected(tester, 'color-blue', true);
    });

    testWidgets('salva as mudanças sem perder data e lembrete', (tester) async {
      await pumpForm(tester, location: '/edit');

      await tester.enterText(find.byType(TextFormField), '  Ler 10 páginas ');
      await tester.tap(find.byKey(const Key('color-pink')));
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      final saved =
          verify(() => repository.update(captureAny())).captured.single
              as Habit;
      expect(saved.id, 1);
      expect(saved.name, 'Ler 10 páginas');
      expect(saved.icon, 'book');
      expect(saved.color, 'pink');
      expect(saved.reminderTime, '20:30');
      expect(saved.createdAt, DateTime(2026, 3, 1));
      verifyNever(
        () => repository.create(
          name: any(named: 'name'),
          createdAt: any(named: 'createdAt'),
          icon: any(named: 'icon'),
          color: any(named: 'color'),
        ),
      );
      expect(find.text('lista'), findsOneWidget);
    });

    testWidgets('hábito que não existe mais mostra mensagem', (tester) async {
      when(() => repository.getById(1)).thenAnswer((_) async => null);

      await pumpForm(tester, location: '/edit');

      expect(find.text('Hábito não encontrado.'), findsOneWidget);
    });
  });
}
