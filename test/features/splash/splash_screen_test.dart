import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/app.dart';
import 'package:kaizen/core/brand/kaizen_logo.dart';
import 'package:kaizen/core/utils/clock.dart';
import 'package:kaizen/features/habits/data/habit_repository.dart';
import 'package:kaizen/features/habits/presentation/habit_list_screen.dart';
import 'package:kaizen/features/habits/presentation/habit_providers.dart';
import 'package:kaizen/features/splash/splash_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockHabitRepository extends Mock implements HabitRepository {}

void main() {
  late MockHabitRepository repository;

  setUp(() {
    repository = MockHabitRepository();
    when(() => repository.getAll()).thenAnswer((_) async => []);
    when(() => repository.getAllCheckIns()).thenAnswer((_) async => {});
  });

  Widget app({bool disableAnimations = false}) => ProviderScope(
    overrides: [
      habitRepositoryProvider.overrideWithValue(repository),
      clockProvider.overrideWithValue(() => DateTime(2026, 3, 10)),
    ],
    child: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: const KaizenApp(),
    ),
  );

  KaizenLogo logo(WidgetTester tester) =>
      tester.widget<KaizenLogo>(find.byType(KaizenLogo));

  testWidgets(
    'começa igual à splash nativa: sem arco e com a semente da seta',
    (tester) async {
      await tester.pumpWidget(app());

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(logo(tester).ringProgress, 0);
      expect(logo(tester).arrowProgress, splashSeedArrowProgress);
      expect(logo(tester).size, splashLogoSize);
    },
  );

  testWidgets('no fim mostra o símbolo inteiro e abre a lista', (tester) async {
    await tester.pumpWidget(app());

    await tester.pump(splashDuration * 0.9);
    expect(logo(tester).ringProgress, 1);
    expect(logo(tester).arrowProgress, 1);
    expect(find.text('kaizen'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Nenhum hábito ainda'), findsOneWidget);
  });

  testWidgets('com animações reduzidas vai direto para a lista', (
    tester,
  ) async {
    await tester.pumpWidget(app(disableAnimations: true));
    await tester.pump(); // quadro em que a splash pede a navegação
    await tester.pump(const Duration(milliseconds: 1));

    // A lista já entrou bem antes do 1 s da animação: ela foi pulada.
    expect(find.byType(HabitListScreen), findsOneWidget);
  });
}
