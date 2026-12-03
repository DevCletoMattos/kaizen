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

final habit = Habit(
  id: 1,
  name: 'Ler',
  icon: 'book',
  color: 'blue',
  reminderTime: '20:30',
  createdAt: DateTime(2026, 3, 1),
);

void main() {
  late MockHabitRepository repository;
  late Set<String> checkIns;

  setUp(() {
    // Toque que não acerta o widget vira erro, não só aviso: senão o teste
    // do dia futuro passaria sem ter tocado no dia.
    WidgetController.hitTestWarningShouldBeFatal = true;
    addTearDown(() => WidgetController.hitTestWarningShouldBeFatal = false);
    repository = MockHabitRepository();
    // 3 dias seguidos no começo do mês e 2 terminando hoje.
    checkIns = {
      '2026-03-02',
      '2026-03-03',
      '2026-03-04',
      '2026-03-09',
      '2026-03-10',
    };
    when(() => repository.getAll()).thenAnswer((_) async => [habit]);
    when(() => repository.getAllCheckIns())
        .thenAnswer((_) async => {1: checkIns});
    when(() => repository.getById(1)).thenAnswer((_) async => habit);
    when(() => repository.getCheckIns(1)).thenAnswer((_) async => checkIns);
  });

  /// Abre o app na lista e toca no hábito para ir ao detalhe.
  Future<void> openDetail(WidgetTester tester) async {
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
    await tester.tap(find.text('Ler'));
    await tester.pumpAndSettle();
  }

  Future<void> tapDay(WidgetTester tester, String key) async {
    final day = find.byKey(Key('day-$key'));
    // ensureVisible só muda a posição da rolagem. O pumpAndSettle redesenha
    // a tela; sem ele, o tap usaria a posição antiga e cairia fora da tela.
    await tester.ensureVisible(day);
    await tester.pumpAndSettle();
    await tester.tap(day);
    await tester.pumpAndSettle();
  }

  testWidgets('mostra o nome, as sequências e o mês', (tester) async {
    await openDetail(tester);

    expect(find.widgetWithText(AppBar, 'Ler'), findsOneWidget);
    expect(find.text('dias em sequência'), findsOneWidget);
    expect(find.text('3 dias'), findsOneWidget); // melhor sequência
    expect(find.text('5 dias'), findsOneWidget); // neste mês
    expect(find.text('Março de 2026'), findsOneWidget);
    expect(find.text('Lembrete às 20:30'), findsOneWidget);
  });

  testWidgets('tocar em um dia passado marca o check-in', (tester) async {
    when(() => repository.toggleCheckIn(1, '2026-03-08')).thenAnswer((_) async {
      checkIns = {...checkIns, '2026-03-08'};
      return true;
    });
    await openDetail(tester);

    await tapDay(tester, '2026-03-08');

    verify(() => repository.toggleCheckIn(1, '2026-03-08')).called(1);
    expect(
      find.bySemanticsLabel(RegExp(r'^8 de março, feito')),
      findsOneWidget,
    );

    // Volta ao topo: a ListView desmonta o que fica longe da área visível.
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('6 dias'), findsOneWidget); // neste mês
  });

  testWidgets('dia futuro não pode ser marcado', (tester) async {
    await openDetail(tester);

    await tapDay(tester, '2026-03-11');

    verifyNever(() => repository.toggleCheckIn(any(), any()));
  });

  testWidgets('não deixa voltar antes do mês de criação', (tester) async {
    await openDetail(tester);

    final previous = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_left_rounded),
    );
    expect(previous.onPressed, isNull);
  });

  testWidgets('hábito apagado mostra mensagem', (tester) async {
    when(() => repository.getById(1)).thenAnswer((_) async => null);

    await openDetail(tester);

    expect(find.text('Hábito não encontrado.'), findsOneWidget);
  });

  testWidgets('Editar abre o formulário com o hábito', (tester) async {
    await openDetail(tester);

    await tester.tap(find.byTooltip('Editar'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Editar hábito'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Ler'), findsOneWidget);
  });

  group('Excluir', () {
    Future<void> openDialog(WidgetTester tester) async {
      await openDetail(tester);
      await tester.tap(find.byTooltip('Excluir'));
      await tester.pumpAndSettle();
    }

    testWidgets('Cancelar não apaga nada', (tester) async {
      await openDialog(tester);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      verifyNever(() => repository.delete(any()));
      expect(find.widgetWithText(AppBar, 'Ler'), findsOneWidget);
    });

    testWidgets('confirmar apaga e volta para a lista', (tester) async {
      when(() => repository.delete(1)).thenAnswer((_) async {
        when(() => repository.getAll()).thenAnswer((_) async => []);
      });
      await openDialog(tester);

      expect(
        find.textContaining('"Ler" e todos os seus check-ins'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
      await tester.pumpAndSettle();

      verify(() => repository.delete(1)).called(1);
      expect(find.text('Ler'), findsNothing);
    });
  });
}
