// Gera os PNGs do ícone do app a partir do KaizenLogo.
//
// Fica em tool/ (e não em test/) para o CI não rodar. Para gerar de novo:
//
//   flutter test tool/generate_icon_test.dart --update-goldens
//   dart run flutter_launcher_icons
//
// O "golden" do flutter_test é usado só como um jeito simples de salvar um
// widget como PNG.
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/core/brand/kaizen_logo.dart';
import 'package:material_ui/material_ui.dart';

const _size = 1024.0;

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view
      ..physicalSize = const Size.square(_size)
      ..devicePixelRatio = 1;
  });

  Future<void> render(
    WidgetTester tester,
    String file, {
    required double logoScale,
    Color? background,
  }) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          child: ColoredBox(
            color: background ?? const Color(0x00000000),
            child: Center(child: KaizenLogo(size: _size * logoScale)),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('../assets/icon/$file'),
    );
  }

  testWidgets('ícone com fundo (iOS e Android antigo)', (tester) async {
    await render(
      tester,
      'icon.png',
      logoScale: 0.72,
      background: BrandColors.iconBackground,
    );
  });

  // No ícone adaptativo, o Android recorta a imagem em formas diferentes
  // (círculo, quadrado...) e só os 66% do centro aparecem sempre. O
  // flutter_launcher_icons ainda põe 16% de margem de cada lado, então o
  // símbolo ocupa 0.88 x 68% ≈ 60% do ícone final.
  testWidgets('frente do ícone adaptativo (Android 8+)', (tester) async {
    await render(tester, 'icon_foreground.png', logoScale: 0.88);
  });
}
