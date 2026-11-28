import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/datas.dart';
import 'comuns.dart';

/// Aparência de um dia na grade.
class EstiloDia {
  const EstiloDia({this.fundo, this.cor = Cores.texto});
  final Color? fundo;
  final Color cor;
}

class GradeMes extends StatelessWidget {
  const GradeMes({
    super.key,
    required this.mes,
    required this.estilo,
    this.onDia,
    this.proporcao = 1,
  });

  final DateTime mes;

  /// Largura ÷ altura de cada dia.
  final double proporcao;
  final EstiloDia Function(String chave) estilo;
  final ValueChanged<String>? onDia;

  @override
  Widget build(BuildContext context) {
    final dias = DateTime(mes.year, mes.month + 1, 0).day;
    final vazios =
        DateTime(mes.year, mes.month).weekday % 7; // começa no domingo
    final hoje = chaveHoje();
    return GridView.count(
      crossAxisCount: 7,
      childAspectRatio: proporcao,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final d in const ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'])
          Center(child: Text(d, style: estiloSub)),
        for (var i = 0; i < vazios; i++) const SizedBox(),
        for (var n = 1; n <= dias; n++)
          _dia(chaveDia(DateTime(mes.year, mes.month, n, 12)), n, hoje),
      ],
    );
  }

  Widget _dia(String chave, int n, String hoje) {
    final e = estilo(chave);
    return Center(
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onDia == null ? null : () => onDia!(chave),
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: e.fundo,
            border: chave == hoje
                ? Border.all(color: Cores.texto, width: 2)
                : null,
          ),
          child: Text(
            '$n',
            style: TextStyle(
              fontSize: 13,
              color: e.cor,
              fontWeight: e.fundo != null ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class Passador extends StatelessWidget {
  const Passador({
    super.key,
    required this.texto,
    required this.onAnterior,
    this.onProximo,
  });
  final String texto;
  final VoidCallback onAnterior;
  final VoidCallback? onProximo;

  Widget _seta(String s, VoidCallback? onTap) => IconButton.filledTonal(
    onPressed: onTap,
    style: IconButton.styleFrom(backgroundColor: Cores.campo),
    icon: Text(s, style: const TextStyle(fontSize: 20)),
  );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _seta('‹', onAnterior),
      Expanded(
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      _seta('›', onProximo),
    ],
  );
}
