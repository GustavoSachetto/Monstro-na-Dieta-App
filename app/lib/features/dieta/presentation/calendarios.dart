import 'package:material_ui/material_ui.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/datas.dart';
import '../../../core/widgets/calendario.dart';
import '../../../core/widgets/comuns.dart';
import '../../../core/widgets/icone.dart';

/// Calendários de dieta (verde) e de treino (laranja), no mesmo mês.
class Calendarios extends StatefulWidget {
  const Calendarios({super.key});

  @override
  State<Calendarios> createState() => _CalendariosState();
}

class _CalendariosState extends State<Calendarios> {
  /// 0 = mês atual, -1 = anterior...
  var deslocamento = 0;

  @override
  Widget build(BuildContext context) {
    final deps = Deps.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([deps.refeicoes, deps.treino]),
      builder: (context, _) {
        final agora = DateTime.now();
        final mes = DateTime(agora.year, agora.month + deslocamento);
        final prefixo = chaveDia(mes).substring(0, 7);
        final resumos = {for (final d in deps.refeicoes.resumos) d.data: d};
        final cumpridos = resumos.values
            .where((d) => d.data.startsWith(prefixo) && d.cumprido)
            .length;
        final treinados = deps.treino.diasComTreino
            .where((d) => d.startsWith(prefixo))
            .length;
        final nomeMes = nomesMeses[mes.month - 1];

        Widget cartao(
          String titulo,
          String icone,
          Color cor,
          GradeMes grade,
          List<Widget> rodape,
        ) => Cartao(
          child: Column(
            children: [
              Row(
                children: [
                  Icone(icone, cor: cor),
                  const SizedBox(width: 8),
                  Text(
                    titulo,
                    style: TextStyle(color: cor, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              Passador(
                texto:
                    '${nomeMes[0].toUpperCase()}${nomeMes.substring(1)} de ${mes.year}',
                onAnterior: () => setState(() => deslocamento--),
                onProximo: deslocamento < 0
                    ? () => setState(() => deslocamento++)
                    : null,
              ),
              grade,
              ...rodape,
            ],
          ),
        );

        return Column(
          children: [
            cartao(
              'Dieta',
              'refeicao',
              Cores.verde,
              GradeMes(
                mes: mes,
                estilo: (chave) {
                  final d = resumos[chave];
                  if (d?.cumprido ?? false) {
                    return const EstiloDia(
                      fundo: Cores.verde,
                      cor: Colors.white,
                    );
                  }
                  if (d?.parcial ?? false) {
                    return const EstiloDia(
                      fundo: Color(0xFFCDEBDC),
                      cor: Cores.verdeEscuro,
                    );
                  }
                  return const EstiloDia();
                },
              ),
              [
                const Text(
                  'Verde forte: cumprido · verde claro: parcial',
                  style: estiloSub,
                ),
                Text(
                  '$cumpridos ${cumpridos == 1 ? 'dia cumprido' : 'dias cumpridos'} no mês',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            cartao(
              'Treino',
              'haltere',
              Cores.laranjaEscuro,
              GradeMes(
                mes: mes,
                estilo: (chave) => deps.treino.diasComTreino.contains(chave)
                    ? const EstiloDia(fundo: Cores.laranja, cor: Colors.white)
                    : const EstiloDia(),
              ),
              [
                Text(
                  '$treinados ${treinados == 1 ? 'dia de treino' : 'dias de treino'} no mês',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
