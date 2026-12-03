// Gera os PNGs da marca a partir do KaizenLogo: ícone do app e imagens da
// splash nativa (Android e iOS).
//
// Fica em tool/ (e não em test/) para o CI não rodar. Para gerar de novo:
//
//   flutter test tool/generate_brand_images_test.dart --update-goldens
//   dart run flutter_launcher_icons
//
// O "golden" do flutter_test é usado só como um jeito simples de salvar um
// widget como PNG.
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen/core/brand/kaizen_logo.dart';
import 'package:kaizen/features/splash/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  /// Renderiza o logo centrado num quadrado de [size] px e salva em [path]
  /// (relativo a esta pasta).
  Future<void> render(
    WidgetTester tester,
    String path, {
    required double size,
    required double logoSize,
    Color background = const Color(0x00000000),
    bool seedOnly = false,
  }) async {
    tester.view
      ..physicalSize = Size.square(size)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          child: ColoredBox(
            color: background,
            child: Center(
              child: KaizenLogo(
                size: logoSize,
                // A "semente": o disco, o K e o começo da seta. O arco e a
                // seta crescem na splash animada (SplashScreen).
                ringProgress: seedOnly ? 0 : 1,
                arrowProgress: seedOnly ? splashSeedArrowProgress : 1,
              ),
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile(path),
    );
  }

  group('ícone do app', () {
    testWidgets('com fundo (iOS e Android antigo)', (tester) async {
      await render(
        tester,
        '../assets/icon/icon.png',
        size: 1024,
        logoSize: 1024 * 0.72,
        background: BrandColors.iconBackground,
      );
    });

    // No ícone adaptativo, o Android recorta a imagem em formas diferentes
    // (círculo, quadrado...) e só os 66% do centro aparecem sempre. O
    // flutter_launcher_icons ainda põe 16% de margem de cada lado, então o
    // símbolo ocupa 0.88 x 68% ≈ 60% do ícone final.
    testWidgets('frente do ícone adaptativo (Android 8+)', (tester) async {
      await render(
        tester,
        '../assets/icon/icon_foreground.png',
        size: 1024,
        logoSize: 1024 * 0.88,
      );
    });
  });

  // Android: um quadrado de 288 dp, o tamanho do ícone da splash do
  // Android 12+ (que só mostra o círculo central de 192 dp). As versões
  // antigas usam a mesma imagem, centrada, em launch_background.xml.
  group('splash nativa do Android', () {
    const densities = {
      'mdpi': 1.0,
      'hdpi': 1.5,
      'xhdpi': 2.0,
      'xxhdpi': 3.0,
      'xxxhdpi': 4.0,
    };
    for (final MapEntry(key: density, value: scale) in densities.entries) {
      testWidgets(density, (tester) async {
        await render(
          tester,
          '../android/app/src/main/res/drawable-$density/splash_logo.png',
          size: 288 * scale,
          logoSize: splashLogoSize * scale,
          seedOnly: true,
        );
      });
    }
  });

  // iOS: a imagem tem o tamanho exato do símbolo; o LaunchScreen.storyboard
  // a centraliza.
  group('splash nativa do iOS', () {
    const dir = '../ios/Runner/Assets.xcassets/LaunchImage.imageset';
    for (final (suffix, scale) in [('', 1.0), ('@2x', 2.0), ('@3x', 3.0)]) {
      testWidgets('LaunchImage$suffix', (tester) async {
        await render(
          tester,
          '$dir/LaunchImage$suffix.png',
          size: splashLogoSize * scale,
          logoSize: splashLogoSize * scale,
          seedOnly: true,
        );
      });
    }
  });
}
