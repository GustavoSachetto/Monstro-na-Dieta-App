import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

/// Barra arredondada com um trecho em degradê que vai e volta.
class Carregando extends StatefulWidget {
  const Carregando({super.key, this.largura = 160, this.trilho = Cores.campo});

  final double largura;

  /// Cor do fundo da barra.
  final Color trilho;

  @override
  State<Carregando> createState() => _CarregandoState();
}

class _CarregandoState extends State<Carregando>
    with SingleTickerProviderStateMixin {
  late final _animacao = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  late final _curva = CurvedAnimation(
    parent: _animacao,
    curve: Curves.easeInOutCubic,
  );

  @override
  void dispose() {
    _curva.dispose();
    _animacao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.carregando,
    child: Container(
      width: widget.largura,
      height: 6,
      decoration: BoxDecoration(
        color: widget.trilho,
        borderRadius: BorderRadius.circular(6),
      ),
      child: AnimatedBuilder(
        animation: _curva,
        builder: (_, _) => Align(
          alignment: Alignment(_curva.value * 2 - 1, 0),
          child: Container(
            width: widget.largura * 0.4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              gradient: const LinearGradient(
                colors: [Color(0xFF2FB57B), Color(0xFF1A7D51)],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
