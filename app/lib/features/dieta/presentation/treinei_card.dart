import 'package:material_ui/material_ui.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/texto.dart';
import '../../../core/widgets/comuns.dart';
import '../../../core/widgets/icone.dart';

/// "Treinei malucão": calorias gastas que precisam ser repostas no dia.
class TreineiCard extends StatelessWidget {
  const TreineiCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Deps.of(context).refeicoes;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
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
                  title: const Text(
                    'Treinei malucão',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    kcal > 0
                        ? '+$kcal kcal para repor hoje · toque para ajustar'
                        : 'informe as calorias gastas',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  onTap: () => _abrir(context),
                ),
              ),
            ),
            if (kcal > 0 && semPendente)
              const Aviso(
                'Todas as refeições de hoje já foram concluídas. Para repor, adicione uma nova refeição.',
              ),
          ],
        );
      },
    );
  }

  Future<void> _abrir(BuildContext context) {
    final c = Deps.of(context).refeicoes;
    final campo = TextEditingController(
      text: c.kcalTreinoHoje > 0 ? '${c.kcalTreinoHoje}' : '',
    );
    String? erro;
    return abrirFolha<void>(context, 'Treinei malucão', (folha) {
      return StatefulBuilder(
        builder: (folha, atualizar) => Column(
          children: [
            Campo(
              'Calorias gastas hoje (kcal)',
              controller: campo,
              numerico: true,
              erro: erro,
            ),
            Botao(
              'Repor no dia',
              onTap: () {
                final kcal = (lerNumero(campo.text) ?? 0).round();
                if (kcal < 1 || kcal > 5000) {
                  atualizar(() => erro = 'Informe um valor entre 1 e 5000.');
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
                child: const Text(
                  'Remover treino de hoje',
                  style: TextStyle(color: Cores.vermelho),
                ),
              ),
          ],
        ),
      );
    });
  }
}
