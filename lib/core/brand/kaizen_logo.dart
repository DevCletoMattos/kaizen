import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Cores fixas da marca, tiradas de `design/logo/splash logo.svg`.
///
/// Não mudam com o tema claro ou escuro, como acontece com qualquer logo
/// (ver docs/DESIGN_SYSTEM.md, seção 8).
abstract final class BrandColors {
  static const emerald900 = Color(0xFF065F46);
  static const emerald800 = Color(0xFF047857);
  static const emerald600 = Color(0xFF059669);
  static const emerald500 = Color(0xFF10B981);
  static const emerald400 = Color(0xFF34D399);
  static const emerald300 = Color(0xFF6EE7B7);

  /// Disco escuro atrás do K.
  static const disk = Color(0xFF061F15);

  /// Sombra suave da seta e da perna do K (`#022C22` com 35% de opacidade).
  static const shadow = Color(0x59022C22);

  /// Fundo do ícone do app.
  static const iconBackground = Color(0xFF0B3D2E);

  /// Fundo da splash (nativa e animada) no tema claro.
  static const splashLight = Color(0xFFF3FAF6);

  /// Fundo da splash (nativa e animada) no tema escuro.
  static const splashDark = Color(0xFF0E1A15);
}

/// O símbolo do Kaizen: um K dentro de um círculo aberto, com o braço de
/// cima virando uma seta (melhoria contínua).
///
/// É o mesmo desenho de `design/logo/splash logo.svg`, feito em código em
/// vez de imagem: fica nítido em qualquer tamanho, tem fundo transparente e
/// cada parte pode ser animada na splash.
class KaizenLogo extends StatelessWidget {
  const KaizenLogo({
    super.key,
    this.size = 160,
    this.ringProgress = 1,
    this.arrowProgress = 1,
  });

  final double size;

  /// Quanto do arco em volta do K está desenhado, de 0 a 1.
  final double ringProgress;

  /// Quanto da seta já cresceu, de 0 a 1.
  final double arrowProgress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo do Kaizen',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: KaizenLogoPainter(
          ringProgress: ringProgress,
          arrowProgress: arrowProgress,
        ),
      ),
    );
  }
}

/// Desenha o símbolo com as coordenadas do SVG, escalado para o widget.
///
/// Ver https://api.flutter.dev/flutter/rendering/CustomPainter-class.html
class KaizenLogoPainter extends CustomPainter {
  KaizenLogoPainter({this.ringProgress = 1, this.arrowProgress = 1});

  final double ringProgress;
  final double arrowProgress;

  // No SVG, o símbolo ocupa um quadrado de 121 unidades centrado no disco:
  // raio 54 mais metade do traço de 13, para cada lado.
  static const _center = Offset(90, 80);
  static const _extent = 121.0;
  static const _strokeWidth = 13.0;

  /// Onde o braço termina no SVG; a ponta da seta é desenhada a partir dele.
  static const _armEnd = Offset(133, 33);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _extent;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-_center.dx, -_center.dy);

    // <circle cx="90" cy="80" r="54" fill="#061F15" />
    canvas.drawCircle(_center, 54, Paint()..color = BrandColors.disk);

    _paintRing(canvas);

    // <path d="M 62 48 L 62 112" stroke="url(#k-grad)" />
    final stem = Path()
      ..moveTo(62, 48)
      ..lineTo(62, 112);
    _strokePath(canvas, stem, _kGradient);

    // <path d="M 62 82 Q 81 85 96 122" stroke="url(#circle-grad)" />
    final leg = Path()
      ..moveTo(62, 82)
      ..quadraticBezierTo(81, 85, 96, 122);
    _strokePath(canvas, leg, _circleGradient, shadow: true);

    _paintArrow(canvas);

    canvas.restore();
  }

  /// Arco do SVG: `<path d="M 64 128 A 54 54 0 1 1 126 36" />`.
  ///
  /// O arco é desenhado em sentido horário, de baixo para cima pela
  /// esquerda, até [ringProgress].
  void _paintRing(Canvas canvas) {
    // Com 0, nem desenha: um traço de comprimento zero com ponta redonda
    // ainda viraria um ponto.
    if (ringProgress <= 0) return;
    final ring = Path()
      ..moveTo(64, 128)
      ..arcToPoint(
        const Offset(126, 36),
        radius: const Radius.circular(54),
        largeArc: true,
      );
    _strokePath(canvas, _partial(ring, ringProgress), _circleGradient);
  }

  /// Braço do K que vira seta. A ponta acompanha o braço enquanto ele cresce.
  void _paintArrow(Canvas canvas) {
    final progress = arrowProgress.clamp(0.0, 1.0);
    if (progress == 0) return;

    // <path d="M 62 82 Q 86 69 133 33" stroke="url(#arrow-grad)" />
    final arm = Path()
      ..moveTo(62, 82)
      ..quadraticBezierTo(86, 69, _armEnd.dx, _armEnd.dy);
    final metric = arm.computeMetrics().first;
    final length = metric.length * progress;
    final end = metric.getTangentForOffset(length)!.position;
    _strokePath(
      canvas,
      metric.extractPath(0, length),
      _arrowGradient,
      shadow: true,
    );

    // <path d="M 112 30 L 136 29 L 134 53" stroke-width="11" />
    final head = Path()
      ..moveTo(112, 30)
      ..lineTo(136, 29)
      ..lineTo(134, 53);
    _strokePath(canvas, head.shift(end - _armEnd), _arrowGradient, width: 11);
  }

  /// Desenha [path] como traço de ponta redonda, como no SVG.
  ///
  /// Com [shadow], desenha antes a sombra do `feDropShadow` do SVG:
  /// deslocada (-1, 2) e desfocada.
  void _strokePath(
    Canvas canvas,
    Path path,
    ui.Gradient gradient, {
    double width = _strokeWidth,
    bool shadow = false,
  }) {
    Paint brush() => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (shadow) {
      canvas.drawPath(
        path.shift(const Offset(-1, 2)),
        brush()
          ..color = BrandColors.shadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
    canvas.drawPath(path, brush()..shader = gradient);
  }

  /// O trecho inicial de [path], de 0 a [progress] do comprimento.
  static Path _partial(Path path, double progress) {
    final metric = path.computeMetrics().first;
    return metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0));
  }

  // Os degradês do <defs> do SVG, com as mesmas coordenadas.
  static final _circleGradient = ui.Gradient.linear(
    const Offset(20, 150),
    const Offset(160, 30),
    const [
      BrandColors.emerald800,
      BrandColors.emerald500,
      BrandColors.emerald400,
    ],
    const [0, 0.5, 1],
  );

  static final _arrowGradient = ui.Gradient.linear(
    const Offset(80, 100),
    const Offset(165, 40),
    const [BrandColors.emerald600, BrandColors.emerald300],
  );

  static final _kGradient = ui.Gradient.linear(
    const Offset(40, 130),
    const Offset(120, 50),
    const [BrandColors.emerald900, BrandColors.emerald500],
  );

  @override
  bool shouldRepaint(KaizenLogoPainter oldDelegate) =>
      oldDelegate.ringProgress != ringProgress ||
      oldDelegate.arrowProgress != arrowProgress;
}

/// O nome "kaizen" com o subtítulo "HÁBITO DIÁRIO", na fonte do sistema.
///
/// Tamanhos e espaçamentos proporcionais aos do SVG (64 e 16).
class KaizenWordmark extends StatelessWidget {
  const KaizenWordmark({super.key, this.fontSize = 48});

  /// Tamanho do "kaizen". O subtítulo é 1/4 disso.
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = fontSize / 64;
    return Semantics(
      label: 'Kaizen, hábito diário',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'kaizen',
            style: theme.textTheme.displayLarge?.copyWith(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: -2 * ratio,
              color: BrandColors.emerald500,
              height: 1,
            ),
          ),
          SizedBox(height: 10 * ratio),
          Text(
            'HÁBITO DIÁRIO',
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: 16 * ratio,
              fontWeight: FontWeight.w700,
              letterSpacing: 5.5 * ratio,
              // Cinza próximo ao do SVG no tema claro; no escuro, a cor
              // secundária do tema mantém o contraste.
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
