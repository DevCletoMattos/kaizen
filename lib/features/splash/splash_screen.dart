import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand/kaizen_logo.dart';
import '../../core/theme/app_tokens.dart';

/// Tamanho do símbolo na splash, em dp. As imagens da splash nativa são
/// geradas com este mesmo tamanho (tool/generate_brand_images_test.dart),
/// para a troca da nativa para esta tela não dar salto.
const splashLogoSize = 150.0;

/// Quanto da seta a splash nativa já mostra. Com o braço começando, o
/// símbolo já se lê como um K; daqui a seta cresce até o fim.
const splashSeedArrowProgress = 0.4;

/// Duração total da animação de abertura.
const splashDuration = Duration(milliseconds: 1000);

/// Splash animada: continua de onde a splash nativa parou (disco, K e o
/// começo da seta) e faz o símbolo crescer.
///
/// 1. O arco se desenha em volta do K e a seta cresce até sair do círculo.
/// 2. O símbolo sobe e o nome "kaizen" aparece embaixo.
/// 3. Abre a tela Hoje.
///
/// Se o aparelho pede menos animações (acessibilidade), vai direto para a
/// tela Hoje. Ver https://docs.flutter.dev/ui/animations/tutorial
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: splashDuration,
  );

  // Cada parte anima em um trecho (Interval) da duração total.
  late final Animation<double> _ring = _curve(0.0, 0.45);
  late final Animation<double> _arrow = _curve(0.15, 0.6);
  late final Animation<double> _reveal = _curve(0.4, 0.85);

  Animation<double> _curve(double begin, double end) => CurvedAnimation(
    parent: _controller,
    curve: Interval(begin, end, curve: Curves.easeOutCubic),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Espera o primeiro quadro: não dá para navegar durante o build.
      WidgetsBinding.instance.addPostFrameCallback((_) => _openHome());
    } else {
      _controller.forward().whenCompleteOrCancel(_openHome);
    }
  }

  void _openHome() {
    if (mounted) context.go('/');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      // Mesmo fundo da splash nativa (ver values/colors.xml no Android).
      backgroundColor: dark ? BrandColors.splashDark : BrandColors.splashLight,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KaizenLogo(
                size: splashLogoSize,
                ringProgress: _ring.value,
                arrowProgress:
                    splashSeedArrowProgress +
                    (1 - splashSeedArrowProgress) * _arrow.value,
              ),
              // O nome entra subindo e aparecendo. O espaço dele cresce
              // junto, então o símbolo sobe aos poucos em vez de pular.
              ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: _reveal.value,
                  child: Opacity(
                    opacity: _reveal.value,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top:
                            AppSpacing.lg + AppSpacing.md * (1 - _reveal.value),
                      ),
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
          ),
          child: const KaizenWordmark(),
        ),
      ),
    );
  }
}
