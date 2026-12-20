import '../../../../core/ui/l10n/formatadores.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/utils/datas.dart';
import '../../../../core/ui/widgets/calendario.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../../../core/ui/l10n/l10n.dart';

/// Seletor de data em um painel que sobe de baixo.
Future<void> folhaData(
  BuildContext context, {
  required String titulo,
  required String atual,
  required ValueChanged<String> onEscolher,
}) => abrirFolha<void>(
  context,
  titulo,
  (_) => _SeletorData(atual: atual, onEscolher: onEscolher),
);

class _SeletorData extends StatefulWidget {
  const _SeletorData({required this.atual, required this.onEscolher});
  final String atual;
  final ValueChanged<String> onEscolher;

  @override
  State<_SeletorData> createState() => _SeletorDataState();
}

class _SeletorDataState extends State<_SeletorData> {
  late DateTime mes = DateTime(
    lerData(widget.atual).year,
    lerData(widget.atual).month,
  );

  void _escolher(String data) {
    widget.onEscolher(data);
    Navigator.of(context).pop();
  }

  Widget _mes(int m) {
    final ligado = m == mes.month;
    final nome = nomeDoMes(m);
    return Material(
      color: ligado ? Cores.verde : Cores.campo,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => mes = DateTime(mes.year, m)),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              nome.substring(0, 3),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: ligado ? Colors.white : Cores.cinza,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        porExtenso(widget.atual),
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: Cores.verde,
        ),
      ),
      const SizedBox(height: 8),
      Passador(
        texto: '${mes.year}',
        onAnterior: () =>
            setState(() => mes = DateTime(mes.year - 1, mes.month)),
        onProximo: () =>
            setState(() => mes = DateTime(mes.year + 1, mes.month)),
      ),
      GridView.count(
        crossAxisCount: 6,
        shrinkWrap: true,
        childAspectRatio: 1.7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        padding: const EdgeInsets.symmetric(vertical: 8),
        physics: const NeverScrollableScrollPhysics(),
        children: [for (var m = 1; m <= 12; m++) _mes(m)],
      ),
      GradeMes(
        mes: mes,
        proporcao: 1.25,
        onDia: _escolher,
        estilo: (chave) => chave == widget.atual
            ? const EstiloDia(fundo: Cores.verde, cor: Colors.white)
            : const EstiloDia(),
      ),
      const SizedBox(height: 8),
      Botao.claro(context.l10n.hoje, onTap: () => _escolher(chaveHoje())),
    ],
  );
}
