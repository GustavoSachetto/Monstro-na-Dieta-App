import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Ícones Lucide (licença ISC), os mesmos da POC.
class Icone extends StatelessWidget {
  const Icone(this.nome, {super.key, this.tamanho = 20, this.cor});

  final String nome;
  final double tamanho;
  final Color? cor;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/icons/$nome.svg',
    width: tamanho,
    height: tamanho,
    colorFilter: ColorFilter.mode(
      cor ?? IconTheme.of(context).color ?? Colors.black,
      BlendMode.srcIn,
    ),
  );
}
