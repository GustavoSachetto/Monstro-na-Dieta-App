import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'icone.dart';

class ItemMenu {
  const ItemMenu(this.icone, this.rotulo);
  final String icone, rotulo;
}

/// Itens fixos; um bloco arredondado desliza até o escolhido.
class BarraMenu extends StatelessWidget {
  const BarraMenu({
    super.key,
    required this.itens,
    required this.indice,
    required this.onTap,
    this.marcar,
  });

  final List<ItemMenu> itens;
  final int indice;
  final ValueChanged<int> onTap;

  /// Envolve cada item, para o guia saber onde ele está.
  final Widget Function(int indice, Widget item)? marcar;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      boxShadow: [
        BoxShadow(
          color: Color(0x1F12402A),
          blurRadius: 20,
          offset: Offset(0, -4),
        ),
      ],
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: SizedBox(
          height: 58,
          child: Stack(
            children: [
              AnimatedAlign(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutBack,
                alignment: Alignment(-1 + 2 * indice / (itens.length - 1), 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / itens.length,
                  heightFactor: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2FB57B), Color(0xFF1A7D51)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final (i, item) in itens.indexed)
                    Expanded(
                      child:
                          marcar?.call(i, _botao(i, item)) ?? _botao(i, item),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _botao(int i, ItemMenu item) {
    final cor = i == indice ? Colors.white : Cores.cinza;
    return Semantics(
      button: true,
      selected: i == indice,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => onTap(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icone(item.icone, tamanho: 23, cor: cor),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.rotulo,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: cor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
