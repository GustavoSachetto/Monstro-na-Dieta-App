import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../domain/entity/passo_tutorial.dart';
import 'alvo_do_guia.dart';
import '../bloc/tutorial_bloc.dart';
import '../../../../core/ui/l10n/l10n.dart';

/// Fundo escurecido, setas no que está sendo explicado e a fala do Tonhão.
class GuiaTutorial extends StatefulWidget {
  const GuiaTutorial(this.controller, {super.key});

  final TutorialBloc controller;

  @override
  State<GuiaTutorial> createState() => _GuiaTutorialState();
}

class _GuiaTutorialState extends State<GuiaTutorial>
    with SingleTickerProviderStateMixin {
  /// Vai e vem das setas.
  late final _pulo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..repeat(reverse: true);

  /// Áreas apontadas, nas coordenadas do guia.
  List<(Rect, double)> _areas = const [];

  @override
  void dispose() {
    _pulo.dispose();
    super.dispose();
  }

  /// Os alvos só existem depois que a aba do passo é desenhada.
  void _medir() {
    if (!mounted) return;
    final caixa = context.findRenderObject() as RenderBox?;
    final passo = widget.controller.passo;
    if (caixa == null || !caixa.hasSize || passo == null) return;
    final origem = caixa.localToGlobal(Offset.zero);
    final areas = <(Rect, double)>[];
    for (final (nome, fracao, partes) in passo.alvos) {
      final r = AlvoDoGuia.posicao(nome)?.shift(-origem);
      if (r == null) continue;
      final largura = r.width / partes;
      areas.add((
        Rect.fromLTWH(r.left + largura * fracao, r.top, largura, r.height),
        _canto(nome, r),
      ));
    }
    if (!listEquals(areas, _areas)) setState(() => _areas = areas);
  }

  /// Arredondamento de cada componente apontado, para o contorno encaixar.
  static double _canto(String nome, Rect r) => switch (nome) {
    'conta' || 'dieta' => 12,
    'tonhao' => r.shortestSide / 2,
    _ when nome.startsWith('menu') => 18,
    _ => 14,
  };

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _medir());
    final c = widget.controller;
    final passo = c.passo!;
    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _pulo,
                builder: (_, _) {
                  WidgetsBinding.instance.addPostFrameCallback((_) => _medir());
                  return CustomPaint(painter: _Setas(_areas, _pulo.value));
                },
              ),
            ),
            SafeArea(
              child: Align(
                alignment: const Alignment(0, 0.1),
                child: _cartao(c, passo),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartao(TutorialBloc c, PassoTutorial passo) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 28),
    constraints: const BoxConstraints(maxWidth: 290),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/images/tonhao/${c.ultimo ? 'flex' : 'normal'}.svg',
                width: 52,
                height: 56,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.passoDe(
                        c.indice + 1,
                        passosDoTutorial.length,
                      ),
                      style: const TextStyle(
                        color: Cores.laranjaEscuro,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      _titulo(passo),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _texto(passo),
            style: const TextStyle(
              color: Cores.cinza,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Botao(
                  context.l10n.pular,
                  cor: Cores.campo,
                  corTexto: Cores.cinza,
                  compacto: true,
                  onTap: c.encerrar,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Botao(
                  c.ultimo ? context.l10n.comecar : context.l10n.proximo,
                  compacto: true,
                  onTap: c.proximo,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Escurece tudo menos os alvos, contorna cada um e aponta uma seta.
class _Setas extends CustomPainter {
  _Setas(this.areas, this.pulo);

  /// Área e o arredondamento do canto.
  final List<(Rect, double)> areas;
  final double pulo;

  @override
  void paint(Canvas canvas, Size size) {
    var sombra = Path()..addRect(Offset.zero & size);
    final contornos = [
      for (final (a, canto) in areas)
        RRect.fromRectAndRadius(a, Radius.circular(canto)),
    ];
    for (final c in contornos) {
      sombra = Path.combine(
        PathOperation.difference,
        sombra,
        Path()..addRRect(c),
      );
    }
    canvas.drawPath(sombra, Paint()..color = const Color(0x99000000));

    final borda = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = Cores.laranja;
    for (final c in contornos) {
      canvas.drawRRect(c, borda);
    }

    for (final (a, _) in areas) {
      if (a.left < 100 && a.width < 100 && size.width >= 700) {
        final ponta = Offset(a.right + 6 + 6 * pulo, a.center.dy);
        _desenhar(
          canvas,
          [
            const Offset(0, 0),
            const Offset(15, -13),
            const Offset(15, -5),
            const Offset(32, -5),
            const Offset(32, 5),
            const Offset(15, 5),
            const Offset(15, 13),
          ].map((p) => ponta + p).toList(),
        );
        continue;
      }
      final paraCima = a.center.dy < size.height / 2;
      final sentido = paraCima ? 1.0 : -1.0;
      final ponta = Offset(
        a.center.dx,
        (paraCima ? a.bottom : a.top) + sentido * (6 + 6 * pulo),
      );
      Offset p(double x, double y) => ponta + Offset(x, y * sentido);
      _desenhar(canvas, [
        p(0, 0),
        p(13, 15),
        p(5, 15),
        p(5, 32),
        p(-5, 32),
        p(-5, 15),
        p(-13, 15),
      ]);
    }
  }

  void _desenhar(Canvas canvas, List<Offset> pontos) {
    final seta = Path()..addPolygon(pontos, true);
    canvas.drawPath(seta, Paint()..color = Cores.laranja);
    canvas.drawPath(
      seta,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_Setas antigo) =>
      antigo.pulo != pulo || antigo.areas != areas;
}

String _titulo(PassoTutorial passo) => switch (passo.numero) {
  1 => textos.guia1Titulo,
  2 => textos.guia2Titulo,
  3 => textos.guia3Titulo,
  4 => textos.guia4Titulo,
  5 => textos.guia5Titulo,
  _ => textos.guia6Titulo,
};

String _texto(PassoTutorial passo) => switch (passo.numero) {
  1 => textos.guia1Texto,
  2 => textos.guia2Texto,
  3 => textos.guia3Texto,
  4 => textos.guia4Texto,
  5 => textos.guia5Texto,
  _ => textos.guia6Texto,
};
