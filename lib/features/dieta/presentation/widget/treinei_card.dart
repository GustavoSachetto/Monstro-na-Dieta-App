import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../refeicoes/presentation/bloc/refeicoes_bloc.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/utils/texto.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../../../core/ui/widgets/icone.dart';
import '../../../../core/ui/l10n/l10n.dart';

/// "Treinei malucão": calorias gastas que precisam ser repostas no dia.
class TreineiCard extends StatelessWidget {
  const TreineiCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<RefeicoesBloc>();
    return Builder(
      builder: (context) {
        final kcal = c.kcalTreinoHoje;
        final semPendente = c.refeicoes.every(
          (r) => c.feitas.containsKey(r.id),
        );
        return Column(
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF8A3D), Color(0xFFE5533D)],
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: const Icone(
                    'haltere',
                    tamanho: 32,
                    cor: Colors.white,
                  ),
                  title: Text(
                    context.l10n.treineiMalucao,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    kcal > 0
                        ? context.l10n.kcalParaRepor(kcal)
                        : context.l10n.informeCaloriasGastas,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  onTap: () => _abrir(context),
                ),
              ),
            ),
            if (kcal > 0 && semPendente) Aviso(context.l10n.todasConcluidas),
          ],
        );
      },
    );
  }

  Future<void> _abrir(BuildContext context) {
    final c = context.read<RefeicoesBloc>();
    final campo = TextEditingController(
      text: c.kcalTreinoHoje > 0 ? '${c.kcalTreinoHoje}' : '',
    );
    String? erro;
    return abrirFolha<void>(context, context.l10n.treineiMalucao, (folha) {
      return StatefulBuilder(
        builder: (folha, atualizar) => Column(
          children: [
            Campo(
              folha.l10n.caloriasGastasHoje,
              controller: campo,
              numerico: true,
              erro: erro,
            ),
            Botao(
              folha.l10n.reporNoDia,
              onTap: () {
                final kcal = (lerNumero(campo.text) ?? 0).round();
                if (kcal < 1 || kcal > 5000) {
                  atualizar(() => erro = textos.valorEntre1e5000);
                  return;
                }
                Navigator.of(folha).pop();
                c.salvarTreino(kcal);
              },
            ),
            if (c.kcalTreinoHoje > 0)
              TextButton(
                onPressed: () {
                  Navigator.of(folha).pop();
                  c.salvarTreino(0);
                },
                child: Text(
                  folha.l10n.removerTreinoHoje,
                  style: const TextStyle(color: Cores.vermelho),
                ),
              ),
          ],
        ),
      );
    });
  }
}
