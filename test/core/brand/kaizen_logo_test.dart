import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/core/brand/kaizen_logo.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('logo tem rótulo para o leitor de tela', (tester) async {
    await pump(tester, const KaizenLogo());

    expect(find.bySemanticsLabel('Logo do Kaizen'), findsOneWidget);
  });

  testWidgets('desenha os quadros da animação sem erro', (tester) async {
    for (final progress in [0.0, 0.3, 1.0]) {
      await pump(
        tester,
        KaizenLogo(ringProgress: progress, arrowProgress: progress),
      );
      expect(tester.takeException(), isNull);
    }
  });

  test('repinta só quando o progresso muda', () {
    final painter = KaizenLogoPainter(ringProgress: 0.5);

    expect(
      painter.shouldRepaint(KaizenLogoPainter(ringProgress: 0.5)),
      isFalse,
    );
    expect(painter.shouldRepaint(KaizenLogoPainter()), isTrue);
  });

  testWidgets('nome da marca é lido como uma frase só', (tester) async {
    await pump(tester, const KaizenWordmark());

    expect(find.bySemanticsLabel('Kaizen, hábito diário'), findsOneWidget);
  });
}
