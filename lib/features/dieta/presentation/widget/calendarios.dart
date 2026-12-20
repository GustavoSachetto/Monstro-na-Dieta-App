import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../treino/presentation/bloc/treino_bloc.dart';
import '../../../refeicoes/presentation/bloc/refeicoes_bloc.dart';
import '../../../../core/ui/l10n/formatadores.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/utils/datas.dart';
import '../../../../core/ui/widgets/calendario.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../../../core/ui/widgets/icone.dart';
import '../../../../core/ui/l10n/l10n.dart';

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
    final refeicoes = context.watch<RefeicoesBloc>();
    final treino = context.watch<TreinoBloc>();
    return Builder(
      builder: (context) {
        final agora = DateTime.now();
        final mes = DateTime(agora.year, agora.month + deslocamento);
        final prefixo = chaveDia(mes).substring(0, 7);
        final resumos = {for (final d in refeicoes.resumos) d.data: d};
        final cumpridos = resumos.values
            .where((d) => d.data.startsWith(prefixo) && d.cumprido)
            .length;
        final treinados = treino.diasComTreino
            .where((d) => d.startsWith(prefixo))
            .length;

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
                texto: mesEAno(mes),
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
              context.l10n.dieta,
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
                Text(context.l10n.calendarioLegenda, style: estiloSub),
                Text(
                  context.l10n.diasCumpridos(cumpridos),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            cartao(
              context.l10n.treino,
              'haltere',
              Cores.laranjaEscuro,
              GradeMes(
                mes: mes,
                estilo: (chave) => treino.diasComTreino.contains(chave)
                    ? const EstiloDia(fundo: Cores.laranja, cor: Colors.white)
                    : const EstiloDia(),
              ),
              [
                Text(
                  context.l10n.diasDeTreino(treinados),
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
