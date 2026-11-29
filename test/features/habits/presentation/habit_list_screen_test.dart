import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('lista vazia mostra mensagem e botão de criar', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KaizenApp()));

    expect(find.text('Nenhum hábito ainda'), findsOneWidget);
    expect(find.text('Novo hábito'), findsOneWidget);
  });

  testWidgets('botão de criar abre o formulário', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KaizenApp()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Novo hábito'), findsOneWidget);
  });

  testWidgets('formulário não salva com nome vazio', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KaizenApp()));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvar'));
    await tester.pump();

    expect(find.text('Dê um nome ao hábito'), findsOneWidget);
  });
}
