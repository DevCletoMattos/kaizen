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

  setUp(() {
    repository = MockHabitRepository();
    when(() => repository.getAll()).thenAnswer((_) async => []);
    when(() => repository.getAllCheckIns()).thenAnswer((_) async => {});
  });

  // A tela sem a splash na frente. Embaixo dela fica uma "lista" de mentira,
  // para onde o formulário volta depois de salvar.
  Future<void> pumpForm(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repository),
          clockProvider.overrideWithValue(() => today),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: GoRouter(
            initialLocation: '/new',
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const Text('lista'),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const HabitFormScreen(),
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
}
