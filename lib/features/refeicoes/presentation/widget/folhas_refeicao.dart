import '../../../alimentos/domain/entity/alimento.dart';
import '../../../../core/ui/l10n/failure_l10n.dart';
import '../../../assistente/presentation/bloc/assistente_bloc.dart';
import '../../../alimentos/presentation/bloc/alimentos_bloc.dart';
import '../../../utensilios/presentation/bloc/utensilios_bloc.dart';
import '../../../abertura/presentation/bloc/conexao_bloc.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/refeicoes_bloc.dart';
import '../../../../core/ui/l10n/formatadores.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/utils/texto.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../../../core/ui/widgets/icone.dart';
import '../../../../core/ui/widgets/imagens.dart';
import '../../../../core/ui/widgets/lista_itens.dart';
import '../../domain/usecase/medir_em_colheres.dart';
import '../../domain/entity/refeicao.dart';
import '../../../../core/ui/l10n/l10n.dart';

Future<void> folhaNovaRefeicao(BuildContext context) => abrirFolha<void>(
  context,
  context.l10n.novaRefeicao,
  (_) => const _NovaRefeicao(),
);

class _NovaRefeicao extends StatefulWidget {
  const _NovaRefeicao();

  @override
  State<_NovaRefeicao> createState() => _NovaRefeicaoState();
}

class _NovaRefeicaoState extends State<_NovaRefeicao> {
  final nome = TextEditingController();
  TextEditingController? percentual;
  String? erro;

  @override
  void dispose() {
    nome.dispose();
    percentual?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.read<RefeicoesBloc>();
    percentual ??= TextEditingController(
      text: '${(100 / (c.refeicoes.length + 1)).round()}',
    );
    return Column(
      children: [
        Campo(context.l10n.nome, controller: nome, erro: erro),
        if (c.refeicoes.isNotEmpty)
          Campo(
            context.l10n.porcentagemDaMetaDoDia,
            controller: percentual!,
            numerico: true,
          ),
        Botao(
          context.l10n.salvar,
          onTap: () async {
            final navegador = Navigator.of(context);
            final falha = await c.adicionar(
              nome.text,
              (lerNumero(percentual!.text) ?? 0).round(),
            );
            if (falha == null) {
              navegador.pop();
            } else if (mounted) {
              setState(() => erro = falha.localizada);
            }
          },
        ),
      ],
    );
  }
}

Future<void> folhaAdicionarAlimento(BuildContext context, Refeicao refeicao) {
  var termo = '';
  final titulo = context.l10n.adicionarEm(refeicao.nome);
  return abrirFolha<void>(context, titulo, (folha) {
    return StatefulBuilder(
      builder: (folha, atualizar) {
        final opcoes = context
            .read<AlimentosBloc>()
            .ativos
            .where(
              (a) =>
                  !refeicao.alimentos.any((x) => x.alimentoId == a.id) &&
                  Busca.combina(a.nome, termo),
            )
            .toList();
        return Column(
          children: [
            Busca(
              dica: folha.l10n.buscarAlimento,
              onChanged: (t) => atualizar(() => termo = t),
            ),
            if (opcoes.isEmpty) Vazio(folha.l10n.nenhumAlimentoEncontrado),
            for (final a in opcoes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Avatar(
                  imagem: imagensDe(a.fotos, a.nome).firstOrNull,
                  reserva: Text(a.nome.substring(0, 1).toUpperCase()),
                ),
                title: Text(
                  a.nome,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${numero(a.qtdReferencia)} ${a.unidade == Unidade.unidade ? textos.unidadeUn : a.unidade.name} · ${a.kcal.round()} kcal',
                      style: estiloSub,
                    ),
                    SelosMacros(
                      p: numero(a.proteina),
                      c: numero(a.carbo),
                      g: numero(a.gordura),
                    ),
                  ],
                ),
                trailing: const CircleAvatar(
                  radius: 15,
                  backgroundColor: Cores.verde,
                  child: Icone('mais', tamanho: 16, cor: Colors.white),
                ),
                onTap: () {
                  Navigator.of(folha).pop();
                  context.read<RefeicoesBloc>().adicionarAlimento(
                    refeicao,
                    a.id!,
                  );
                },
              ),
          ],
        );
      },
    );
  });
}

/// Quantidade do alimento na refeição e quanto isso dá em colheres. Sem
/// [editavel] (refeição já concluída) a quantidade só serve para a conversão.
Future<void> folhaQuantidade(
  BuildContext context,
  Refeicao refeicao,
  int alimentoId,
  double quantidade, {
  required bool editavel,
}) {
  final alimento = context.read<AlimentosBloc>().porId(alimentoId)!;
  final personalizada = refeicao.alimentos.any(
    (x) => x.alimentoId == alimentoId && x.quantidade != null,
  );
  final campo = TextEditingController(text: numero(quantidade));
  String? erro;
  return abrirFolha<void>(context, alimento.nome, (folha) {
    return StatefulBuilder(
      builder: (folha, atualizar) {
        final qtd = lerNumero(campo.text) ?? 0;
        final colheres = colheresPorTamanho(
          context.read<UtensiliosBloc>().todos,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Campo(
              folha.l10n.quantidadeEm(
                alimento.unidade == Unidade.unidade
                    ? textos.unidadeUn
                    : alimento.unidade.name,
              ),
              controller: campo,
              numerico: true,
              erro: erro,
              onChanged: (_) => atualizar(() => erro = null),
            ),
            if (editavel) ...[
              Botao(
                folha.l10n.salvarQuantidade,
                onTap: () {
                  final nova = lerNumero(campo.text) ?? 0;
                  if (nova <= 0 || nova > 5000) {
                    atualizar(() => erro = textos.quantidadeInvalida);
                    return;
                  }
                  Navigator.of(folha).pop();
                  context.read<RefeicoesBloc>().definirQuantidade(
                    refeicao.id!,
                    alimentoId,
                    nova,
                  );
                },
              ),
              if (personalizada) ...[
                const SizedBox(height: 8),
                Botao.claro(
                  folha.l10n.voltarAoAutomatico,
                  onTap: () {
                    Navigator.of(folha).pop();
                    context.read<RefeicoesBloc>().definirQuantidade(
                      refeicao.id!,
                      alimentoId,
                      null,
                    );
                  },
                ),
              ],
              const SizedBox(height: 12),
            ],
            if (alimento.mlPorUnidade <= 0)
              Vazio(folha.l10n.semVolumeMedido)
            else if (colheres.isEmpty)
              Vazio(folha.l10n.cadastreUmaColher)
            else ...[
              for (final c in colheres)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    c.nome,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${numero(c.capacidadeMl)} ml',
                    style: estiloSub,
                  ),
                  trailing: Text(
                    emColheres(alimento, qtd, c),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Cores.verde,
                    ),
                  ),
                ),
              Text(folha.l10n.colherRasa, style: estiloSub),
            ],
            if (!context.read<ConexaoBloc>().semInternet) ...[
              const SizedBox(height: 10),
              Botao(
                folha.l10n.pedirAoTonhao,
                cor: Cores.laranja,
                onTap: () {
                  Navigator.of(folha).pop();
                  context.read<AssistenteBloc>().abrir();
                  context.read<AssistenteBloc>().enviar(
                    textos.perguntaColheres(
                      numero(qtd > 0 ? qtd : alimento.qtdReferencia),
                      alimento.unidade == Unidade.unidade
                          ? textos.unidadeUn
                          : alimento.unidade.name,
                      alimento.nome,
                    ),
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  });
}
