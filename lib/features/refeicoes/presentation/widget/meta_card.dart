import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/refeicoes_bloc.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../../../core/ui/widgets/icone.dart';
import '../../../../core/ui/l10n/l10n.dart';

/// Cartão da meta: ao tocar, detalha calorias e macros.
class MetaCard extends StatefulWidget {
  const MetaCard({super.key});

  @override
  State<MetaCard> createState() => _MetaCardState();
}

class _MetaCardState extends State<MetaCard> {
  var aberto = false;

  @override
  Widget build(BuildContext context) {
    context.watch<RefeicoesBloc>();
    return _conteudo(context);
  }

  Widget _conteudo(BuildContext context) {
    final c = context.read<RefeicoesBloc>();
    final meta = c.metaDoDia;
    final t = c.consumido;
    double fracao(double v, double alvo) => alvo > 0 ? v / alvo : 0;
    final pct = (fracao(t.kcal, meta.kcal) * 100).round();
    const branco = TextStyle(color: Colors.white, fontSize: 13);

    Widget linha(
      String nome,
      double v,
      double alvo,
      String un,
      Color cor,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(nome, style: branco)),
              Text(
                '${v.round()} / ${alvo.round()} $un · ${(fracao(v, alvo) * 100).round()}%',
                style: branco,
              ),
            ],
          ),
          const SizedBox(height: 5),
          LinearProgressIndicator(
            value: fracao(v, alvo).clamp(0, 1),
            minHeight: 7,
            color: cor,
            backgroundColor: Colors.white24,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Cores.laranja,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => setState(() => aberto = !aberto),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${context.l10n.metaDoDia}${c.kcalTreinoHoje > 0 ? context.l10n.metaTreino(c.kcalTreinoHoje) : ''}',
                        style: branco,
                      ),
                    ),
                    Text('${context.l10n.detalhes} ', style: branco),
                    AnimatedRotation(
                      turns: aberto ? .5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: const Icone(
                        'seta',
                        tamanho: 16,
                        cor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    height: 28,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(
                            end: fracao(t.kcal, meta.kcal).clamp(0, 1),
                          ),
                          duration: const Duration(milliseconds: 700),
                          builder: (_, v, _) => LinearProgressIndicator(
                            value: v,
                            color: Colors.white,
                            backgroundColor: Colors.black26,
                          ),
                        ),
                        Center(
                          child: Text(
                            '$pct%',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: pct > 50
                                  ? Cores.laranjaEscuro
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Revelar(
                  visivel: aberto,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Column(
                      children: [
                        linha(
                          context.l10n.calorias,
                          t.kcal,
                          meta.kcal,
                          'kcal',
                          Colors.white,
                        ),
                        linha(
                          context.l10n.proteina,
                          t.proteina,
                          meta.proteina,
                          'g',
                          const Color(0xFFFFD166),
                        ),
                        linha(
                          context.l10n.carboidrato,
                          t.carbo,
                          meta.carbo,
                          'g',
                          const Color(0xFF8ECBFF),
                        ),
                        linha(
                          context.l10n.gordura,
                          t.gordura,
                          meta.gordura,
                          'g',
                          const Color(0xFFFFE0DC),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
