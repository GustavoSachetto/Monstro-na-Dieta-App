import '../../../../core/ui/l10n/formatadores.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/treino_bloc.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../domain/usecase/modelos_treino.dart';
import '../../../../core/ui/l10n/l10n.dart';

Future<void> folhaExercicio(BuildContext context) {
  final c = context.read<TreinoBloc>();
  final nome = TextEditingController();
  final repeticao = TextEditingController(text: '3 x 12');
  String? erro;
  return abrirFolha<void>(context, context.l10n.novoExercicio, (folha) {
    return StatefulBuilder(
      builder: (folha, atualizar) => Column(
        children: [
          Campo(folha.l10n.exercicio, controller: nome, erro: erro),
          Campo(folha.l10n.repeticao, controller: repeticao),
          Botao(
            folha.l10n.salvar,
            onTap: () {
              if (nome.text.trim().isEmpty || repeticao.text.trim().isEmpty) {
                atualizar(() => erro = textos.preenchaExercicio);
                return;
              }
              Navigator.of(folha).pop();
              c.adicionarExercicio(nome.text.trim(), repeticao.text.trim());
            },
          ),
        ],
      ),
    );
  });
}

Future<void> folhaModelo(BuildContext context) => abrirFolha<void>(
  context,
  context.l10n.modeloDeTreino,
  (_) => const _Modelo(),
);

class _Modelo extends StatefulWidget {
  const _Modelo();

  @override
  State<_Modelo> createState() => _ModeloState();
}

class _ModeloState extends State<_Modelo> {
  /// Substituir o treino atual pede um segundo toque.
  var confirmando = false;
  Timer? _espera;

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TreinoBloc>();
    return Builder(
      builder: (context) {
        final modelo = c.modelo;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Alternador<String>(
              valor: modelo.keys.join(),
              opcoes: [
                for (final n in modelosTreino.keys) OpcaoAlternador(n, n),
              ],
              onChanged: c.escolherModelo,
            ),
            Text(context.l10n.toqueNaLetra, style: estiloSub),
            for (final grupo in gruposMusculares)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        nomeDoGrupo(grupo),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    for (final letra in modelo.keys)
                      Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: SizedBox.square(
                          dimension: 36,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            style: IconButton.styleFrom(
                              backgroundColor: modelo[letra]!.contains(grupo)
                                  ? Cores.verde
                                  : Cores.campo,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            onPressed: () => c.moverGrupo(grupo, letra),
                            icon: Text(
                              letra,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: modelo[letra]!.contains(grupo)
                                    ? Colors.white
                                    : Cores.cinza,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            if (c.maquinas.isEmpty)
              Vazio(context.l10n.cadastreMaquinas)
            else
              Botao(
                confirmando
                    ? context.l10n.substituirTreino
                    : context.l10n.separarTreino,
                cor: Cores.laranja,
                onTap: () {
                  _espera?.cancel();
                  if (c.exercicios.isNotEmpty && !confirmando) {
                    setState(() => confirmando = true);
                    _espera = Timer(
                      const Duration(milliseconds: 3500),
                      () => setState(() => confirmando = false),
                    );
                    return;
                  }
                  Navigator.of(context).pop();
                  c.separar();
                },
              ),
          ],
        );
      },
    );
  }
}
