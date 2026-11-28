import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Guia tracejada sobre a câmera, numa área de referência de 160 × 90.
class MiraPainter extends CustomPainter {
  const MiraPainter(this.mira);
  final String mira;

  static RRect _caixa(double x, double y, double l, double a, double r) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, l, a), Radius.circular(r));

  static Path _linha(List<double> pontos) {
    final p = Path()..moveTo(pontos[0], pontos[1]);
    for (var i = 2; i < pontos.length; i += 2) {
      p.lineTo(pontos[i], pontos[i + 1]);
    }
    return p;
  }

  static Path _colher(double y) => Path()
    ..addOval(Rect.fromCenter(center: Offset(50, y), width: 44, height: 30))
    ..addRRect(_caixa(72, y - 4, 60, 8, 4));

  /// (contorno, trena)
  (Path, Path?) _formas() => switch (mira) {
    'frente' => (Path()..addRRect(_caixa(45, 18, 70, 54, 7)), null),
    'diagonal' => (
      _linha([80, 12, 118, 29, 118, 61, 80, 80, 42, 61, 42, 29, 80, 12])
        ..addPath(_linha([42, 29, 80, 47, 118, 29]), Offset.zero)
        ..addPath(_linha([80, 47, 80, 80]), Offset.zero),
      null,
    ),
    'rotulo' => (
      [18.0, 32.0, 44.0, 56.0, 68.0].fold(
        Path()..addRRect(_caixa(50, 6, 60, 78, 3)),
        (p, y) => p..addPath(_linha([57, y, 103, y]), Offset.zero),
      ),
      null,
    ),
    'cima' => (
      Path()..addRRect(_caixa(42, 15, 68, 48, 7)),
      _linha([42, 73, 110, 73])
        ..addPath(_linha([120, 15, 120, 63]), Offset.zero),
    ),
    'lado' => (
      Path()
        ..addRRect(_caixa(40, 36, 66, 40, 4))
        ..addPath(_linha([25, 76, 135, 76]), Offset.zero),
      _linha([118, 14, 118, 76]),
    ),
    'colher' => (_colher(45), null),
    'colherDiagonal' => (
      _colher(45).transform(
        (Matrix4.identity()
              ..translateByDouble(80, 45, 0, 1)
              ..rotateZ(-25 * pi / 180)
              ..translateByDouble(-80, -45, 0, 1))
            .storage,
      ),
      null,
    ),
    'colherCima' => (_colher(40), _linha([28, 68, 132, 68])),
    'colherLado' => (
      Path()
        ..moveTo(30, 56)
        ..lineTo(76, 56)
        ..cubicTo(74, 78, 32, 78, 30, 56)
        ..moveTo(76, 58)
        ..cubicTo(96, 62, 110, 70, 130, 70)
        ..moveTo(20, 74)
        ..lineTo(152, 74),
      _linha([144, 20, 144, 76]),
    ),
    'balanca' => (Path()..addRRect(_caixa(45, 30, 70, 30, 4)), null),
    'maquina' => (Path()..addRRect(_caixa(36, 8, 88, 74, 8)), null),
    // prato à esquerda, mão aberta à direita
    'prato' => (
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(60, 45), radius: 36))
        ..addRRect(_caixa(114, 18, 6, 40, 3))
        ..addRRect(_caixa(122, 12, 6, 46, 3))
        ..addRRect(_caixa(130, 16, 6, 42, 3))
        ..addRRect(_caixa(138, 24, 6, 34, 3))
        ..addRRect(_caixa(114, 56, 30, 28, 10))
        ..addPath(_linha([114, 70, 101, 51, 106, 48, 117, 60]), Offset.zero),
      null,
    ),
    _ => (Path(), null),
  };

  static Path _tracejar(Path origem, double traco, double vao) {
    final saida = Path();
    for (final m in origem.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += traco + vao) {
        saida.addPath(m.extractPath(d, min(d + traco, m.length)), Offset.zero);
      }
    }
    return saida;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final escala = min(size.width / 160, size.height / 90);
    canvas.translate(
      (size.width - 160 * escala) / 2,
      (size.height - 90 * escala) / 2,
    );
    canvas.scale(escala);
    final (contorno, trena) = _formas();
    Paint pincel(Color cor, double largura) => Paint()
      ..style = PaintingStyle.stroke
      ..color = cor
      ..strokeWidth = largura;
    final tracejado = _tracejar(contorno, 4, 3);
    canvas.drawPath(tracejado, pincel(Colors.black45, 2));
    canvas.drawPath(tracejado, pincel(Colors.white, 1));
    if (trena != null) {
      canvas.drawPath(
        _tracejar(trena, 1, 3),
        pincel(const Color(0xFFFFD23F), 3),
      );
    }
  }

  @override
  bool shouldRepaint(MiraPainter antigo) => antigo.mira != mira;
}
