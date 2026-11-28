import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/texto.dart';
import 'demonstracoes.g.dart';
import 'demonstracoes_extras.dart';
import 'olhos.dart';

/// Variações que usam a animação de um movimento já desenhado.
const _parecidos = {
  'puxador frente': 'puxada na frente',
  'cadeira adutora': 'cadeira adutora (fechar)',
  'cadeira abdutora': 'cadeira abdutora (abrir)',
  'panturrilha sentada': 'panturrilha sentada (máquina)',
  'peck deck (crucifixo)': 'peck deck',
  'tríceps corda': 'tríceps na polia',
  'tríceps pulley barra (pronada)': 'tríceps na polia',
  'abdominal remador (militar)': 'abdominal',
  'leg press 45°': 'leg press',
  'puxador frente aberto': 'puxada na frente',
  'remada baixa com triângulo': 'remada baixa',
  'rosca direta com halteres': 'rosca direta',
};

/// Nome da animação usada pelo exercício.
String chaveDaAnimacao(String exercicio) {
  final nome = exercicio.trim().toLowerCase();
  return _parecidos[nome] ?? nome;
}

List<Peca>? pecasDe(String exercicio) {
  final chave = chaveDaAnimacao(exercicio);
  return demonstracoesExtras[chave] ?? demonstracoes[chave];
}

bool temDemonstracao(String exercicio) =>
    pecasDe(exercicio) != null && semAcento(exercicio).isNotEmpty;

/// Exemplo animado do exercício: vai da posição inicial à final e volta.
class Demonstracao extends StatefulWidget {
  const Demonstracao(this.exercicio, {super.key, this.tamanho = 60});
  final String exercicio;
  final double tamanho;

  @override
  State<Demonstracao> createState() => _DemonstracaoState();
}

class _DemonstracaoState extends State<Demonstracao>
    with SingleTickerProviderStateMixin {
  late final AnimationController animacao = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    animacao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: CustomPaint(
      size: Size.square(widget.tamanho),
      painter: _DemoPainter(
        pecasDe(widget.exercicio)!,
        olhares[chaveDaAnimacao(widget.exercicio)],
        CurvedAnimation(parent: animacao, curve: Curves.easeInOut),
      ),
    ),
  );
}

class _DemoPainter extends CustomPainter {
  _DemoPainter(this.pecas, this.olhar, this.t) : super(repaint: t);

  final List<Peca> pecas;
  final Olhar? olhar;
  final Animation<double> t;

  /// Caminhos com comandos M, L, H e V (maiúsculos absolutos, minúsculos relativos),
  /// como lista de pontos; `true` marca o início de um traço.
  static List<(bool, Offset)> _pontos(String d) {
    final saida = <(bool, Offset)>[];
    var atual = Offset.zero;
    for (final m in RegExp(r'([MLHVmlhv])([^MLHVmlhv]*)').allMatches(d)) {
      var comando = m.group(1)!;
      final n = RegExp(r'-?\d*\.?\d+')
          .allMatches(m.group(2)!)
          .map((x) => double.parse(x.group(0)!))
          .toList();
      final relativo = comando == comando.toLowerCase();
      comando = comando.toUpperCase();
      final passo = comando == 'H' || comando == 'V' ? 1 : 2;
      for (var i = 0; i + passo <= n.length; i += passo) {
        final base = relativo ? atual : Offset.zero;
        atual = switch (comando) {
          'H' => Offset(base.dx + n[i], atual.dy),
          'V' => Offset(atual.dx, base.dy + n[i]),
          _ => base + Offset(n[i], n[i + 1]),
        };
        saida.add((comando == 'M' && i == 0, atual));
      }
    }
    return saida;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 96);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 96, 96),
      Paint()..color = const Color(0xFFEEF4F1),
    );
    canvas.drawLine(
      const Offset(6, 89),
      const Offset(90, 89),
      Paint()
        ..color = const Color(0xFFB9C8C0)
        ..strokeWidth = 2,
    );
    for (final peca in pecas) {
      switch (peca) {
        case Linha():
          final a = _pontos(peca.inicio), b = _pontos(peca.fim);
          final caminho = Path();
          for (var i = 0; i < a.length; i++) {
            final p = Offset.lerp(
              a[i].$2,
              i < b.length ? b[i].$2 : a[i].$2,
              t.value,
            )!;
            a[i].$1 ? caminho.moveTo(p.dx, p.dy) : caminho.lineTo(p.dx, p.dy);
          }
          canvas.drawPath(
            caminho,
            Paint()
              ..style = PaintingStyle.stroke
              ..color = Color(peca.cor)
              ..strokeWidth = peca.largura
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round,
          );
        case Bola():
          final centro = Offset.lerp(
            Offset(peca.x1, peca.y1),
            Offset(peca.x2, peca.y2),
            t.value,
          )!;
          canvas.drawCircle(
            centro,
            peca.raio,
            Paint()..color = Color(peca.cor),
          );
          // a única bola grande cor de pele é a cabeça
          if (peca.cor == _pele && peca.raio >= 8) _olhos(canvas, centro);
      }
    }
  }

  static const _pele = 0xFFE9B48C;

  void _olhos(Canvas canvas, Offset cabeca) {
    final o = olhar;
    if (o == null) return;
    for (var i = 0; i < o.inicio.length; i++) {
      canvas.drawCircle(
        cabeca + Offset.lerp(o.inicio[i], o.fim[i], t.value)!,
        1.5,
        Paint()..color = const Color(0xFF2B3430),
      );
    }
  }

  @override
  bool shouldRepaint(_DemoPainter antigo) => antigo.pecas != pecas;
}
