import '../../../alimentos/presentation/bloc/alimentos_bloc.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/refeicoes_bloc.dart';
import '../../../abertura/presentation/bloc/conexao_bloc.dart';
import '../../../../core/ui/l10n/formatadores.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/responsivo.dart';
import '../../../../core/ui/captura/captura_page.dart';
import '../../../../core/ui/captura/roteiros.dart';
import '../../../foto/domain/entity/foto.dart';
import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../../tutorial/presentation/widget/alvo_do_guia.dart';
import '../../../../core/ui/widgets/icone.dart';
import '../../../../core/ui/widgets/imagens.dart';
import '../../domain/entity/macros.dart';
import '../../domain/entity/refeicao.dart';
import '../../domain/entity/registro_refeicao.dart';
import 'comi_fora_page.dart';
import '../widget/folhas_refeicao.dart';
import '../widget/meta_card.dart';
import '../../../../core/ui/l10n/l10n.dart';

class RefeicoesPage extends StatefulWidget {
  const RefeicoesPage({super.key});

  @override
  State<RefeicoesPage> createState() => _RefeicoesPageState();
}

class _RefeicoesPageState extends State<RefeicoesPage> {
  /// Só neste modo aparecem excluir e adicionar. Trocar de aba sai dele.
  var editando = false;

  /// Refeição aguardando o segundo toque para ser excluída.
  int? confirmando;
  Timer? _espera;

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  void _pedirExclusao(Refeicao r) {
    _espera?.cancel();
    if (confirmando == r.id) {
      setState(() => confirmando = null);
      context.read<RefeicoesBloc>().excluir(r);
      return;
    }
    setState(() => confirmando = r.id);
    _espera = Timer(
      const Duration(seconds: 3),
      () => setState(() => confirmando = null),
    );
  }

  Future<void> _comiFora(Refeicao r) async {
    final navegador = Navigator.of(context);
    final fotos = await capturar(context, Roteiro.prato);
    final foto = fotos?[FinalidadeFoto.prato]?.firstOrNull;
    if (foto == null) return;
    await navegador.push(
      MaterialPageRoute<void>(builder: (_) => ComiForaPage(r, foto)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<RefeicoesBloc>();
    context.watch<AlimentosBloc>();
    context.watch<ConexaoBloc>();
    return Builder(
      builder: (context) => Tela(
        larga: true,
        children: [
          Titulo(
            context.l10n.refeicoes,
            acao: AlvoDoGuia(
              'editar',
              child: BotaoEditar(
                editando: editando,
                onTap: () => setState(() => editando = !editando),
              ),
            ),
          ),
          const MetaCard(),
          Grade(
            children: [
              for (final r in c.refeicoes)
                KeyedSubtree(key: ValueKey(r.id), child: _cartao(r)),
            ],
          ),
          Revelar(
            visivel: editando,
            child: Botao(
              context.l10n.novaRefeicao,
              icone: 'mais',
              onTap: () => folhaNovaRefeicao(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartao(Refeicao r) {
    final c = context.read<RefeicoesBloc>();
    final registro = c.feitas[r.id];
    final concluida = registro != null;
    final fora = registro?.origem == Origem.fora;
    final extra = (c.extras[r.id] ?? 0).round();
    return Cartao(
      borda: concluida ? Cores.verde : Cores.borda,
      cor: concluida ? const Color(0xFFF6FBF8) : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.nome,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text.rich(
                      TextSpan(
                        style: estiloSub,
                        children: [
                          TextSpan(
                            text: context.l10n.percentualDaMeta(
                              r.percentualMeta,
                            ),
                          ),
                          if (extra > 0)
                            TextSpan(
                              text: context.l10n.extraTreino(extra),
                              style: const TextStyle(
                                color: Cores.laranjaEscuro,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (editando && c.refeicoes.length > 1) ...[
                _seta(r, -1),
                const SizedBox(width: 6),
                _seta(r, 1),
                const SizedBox(width: 6),
              ],
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (filho, a) =>
                    ScaleTransition(scale: a, child: filho),
                child: !editando
                    ? Botao(
                        key: const ValueKey('concluir'),
                        concluida
                            ? context.l10n.concluida
                            : context.l10n.concluir,
                        icone: 'ok',
                        compacto: true,
                        cor: concluida ? Cores.verde : Cores.verdeClaro,
                        corTexto: concluida ? Colors.white : Cores.verde,
                        onTap: () => concluida ? c.desfazer(r) : c.concluir(r),
                      )
                    : c.refeicoes.length > 1
                    ? Botao(
                        key: const ValueKey('excluir'),
                        confirmando == r.id ? context.l10n.excluirPergunta : '',
                        icone: confirmando == r.id ? null : 'lixo',
                        compacto: true,
                        cor: confirmando == r.id
                            ? Cores.vermelho
                            : const Color(0xFFFDECEB),
                        corTexto: confirmando == r.id
                            ? Colors.white
                            : Cores.vermelho,
                        onTap: () => _pedirExclusao(r),
                      )
                    : const SizedBox(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (fora && !editando)
            _comidaFora(r, registro!)
          else
            _tabela(
              r,
              concluida && !editando
                  ? registro.itens
                  : c.plano[r.id] ?? const [],
            ),
          Revelar(
            visivel: !editando,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: fora
                  ? BotaoTracejado(
                      context.l10n.desfazerVoltarPlanejado,
                      onTap: () => c.desfazer(r),
                    )
                  : concluida || context.read<ConexaoBloc>().semInternet
                  ? const SizedBox()
                  : BotaoTracejado(
                      context.l10n.comiFora,
                      icone: 'camera',
                      onTap: () => _comiFora(r),
                    ),
            ),
          ),
          Revelar(
            visivel: editando,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Botao.claro(
                context.l10n.adicionarAlimento,
                icone: 'mais',
                onTap: () => folhaAdicionarAlimento(context, r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Muda a posição da refeição; apagada quando já está na ponta.
  Widget _seta(Refeicao r, int passo) {
    final c = context.read<RefeicoesBloc>();
    final posicao = c.refeicoes.indexWhere((x) => x.id == r.id) + passo;
    final pode = posicao >= 0 && posicao < c.refeicoes.length;
    return IconButton(
      tooltip: passo < 0
          ? context.l10n.subir(r.nome)
          : context.l10n.descer(r.nome),
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor: Cores.campo,
        disabledBackgroundColor: Cores.campo,
      ),
      onPressed: pode ? () => c.mover(r, passo) : null,
      icon: RotatedBox(
        quarterTurns: passo < 0 ? 1 : 3,
        child: Icone(
          'voltar',
          tamanho: 18,
          cor: pode ? Cores.texto : Cores.borda,
        ),
      ),
    );
  }

  Widget _tabela(Refeicao r, List<RegistroItem> itens) {
    if (itens.isEmpty) return Vazio(context.l10n.nenhumAlimentoEscolhido);
    const cabecalho = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: Cores.cinza,
    );
    final total = Macros.somar(itens.map((i) => i.macros));

    List<Widget> numeros(Macros m, TextStyle estilo) => [
      for (final v in [m.proteina, m.carbo, m.gordura, m.kcal])
        SizedBox(
          width: 38,
          child: Text(
            '${v.round()}',
            textAlign: TextAlign.right,
            style: estilo,
          ),
        ),
    ];

    Widget linha(
      Widget nome,
      List<Widget> colunas, {
      Widget? acao,
      bool borda = true,
    }) => Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: borda
            ? const Border(bottom: BorderSide(color: Cores.borda))
            : null,
      ),
      child: Row(
        children: [
          Expanded(child: nome),
          ...colunas,
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: editando ? 30 : 0,
            child: editando ? acao : null,
          ),
        ],
      ),
    );

    return Column(
      children: [
        linha(Text(context.l10n.colAlimento, style: cabecalho), [
          for (final t in [
            context.l10n.colProteina,
            context.l10n.colCarbo,
            context.l10n.colGordura,
            context.l10n.colKcal,
          ])
            SizedBox(
              width: 38,
              child: Text(t, textAlign: TextAlign.right, style: cabecalho),
            ),
        ]),
        for (final item in itens)
          linha(
            InkWell(
              onTap: item.alimentoId == null
                  ? null
                  : () => folhaQuantidade(
                      context,
                      r,
                      item.alimentoId!,
                      item.quantidade,
                      editavel:
                          editando ||
                          !context.read<RefeicoesBloc>().feitas.containsKey(
                            r.id,
                          ),
                    ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.descricao,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '${numero(item.quantidade)} ${item.unidade == 'unidade' ? textos.unidadeUn : item.unidade} ',
                        style: estiloSub,
                      ),
                      const Icone('lapis', tamanho: 12, cor: Cores.verde),
                    ],
                  ),
                ],
              ),
            ),
            numeros(item.macros, const TextStyle(fontSize: 13)),
            acao: InkWell(
              onTap: () => context.read<RefeicoesBloc>().removerAlimento(
                r,
                item.alimentoId!,
              ),
              child: Semantics(
                label: context.l10n.remover(item.descricao),
                child: const Text(
                  '×',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: Cores.vermelho, fontSize: 18),
                ),
              ),
            ),
          ),
        linha(
          Text(
            context.l10n.total,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Cores.verde,
            ),
          ),
          numeros(
            total,
            const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Cores.verde,
            ),
          ),
          borda: false,
        ),
      ],
    );
  }

  Widget _comidaFora(Refeicao r, RegistroRefeicao registro) {
    final t = registro.total;
    final dados = registro.foto?.dados;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (dados != null) ...[
              Miniaturas([Imagem.bytes(dados)], tamanho: 72),
              const SizedBox(width: 12),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text(context.l10n.comiFora),
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  '${t.kcal.round()} kcal',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  context.l10n.resumoMacros(
                    t.proteina.round(),
                    t.carbo.round(),
                    t.gordura.round(),
                  ),
                  style: estiloSub,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          registro.itens
              .map((i) => '${i.descricao} ${numero(i.quantidade)} g')
              .join(' · '),
          style: estiloSub,
        ),
      ],
    );
  }
}
