import 'package:material_ui/material_ui.dart';

/// A partir desta largura de tela (tablet ou celular deitado) o menu vai para
/// a lateral e o conteúdo se abre em colunas.
const larguraDeTablet = 700.0;

bool telaLarga(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= larguraDeTablet;

/// Centraliza telas de coluna única (login, formulários, abertura).
class Estreito extends StatelessWidget {
  const Estreito({super.key, required this.child, this.largura = 460});

  final Widget child;
  final double largura;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: largura),
      child: child,
    ),
  );
}

/// Em espaço largo, reparte os itens em duas colunas, na ordem esquerda,
/// direita; no celular, é uma lista comum.
class Grade extends StatelessWidget {
  const Grade({super.key, required this.children});

  final List<Widget> children;

  static const _larguraParaDuas = 600.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limites) {
      Widget coluna(Iterable<Widget> itens) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [...itens],
      );
      if (limites.maxWidth < _larguraParaDuas || children.length < 2) {
        return coluna(children);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final lado in [0, 1]) ...[
            if (lado == 1) const SizedBox(width: 12),
            Expanded(
              child: coluna([
                for (var i = lado; i < children.length; i += 2) children[i],
              ]),
            ),
          ],
        ],
      );
    },
  );
}
