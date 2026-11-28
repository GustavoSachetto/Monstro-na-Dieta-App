import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/captura/captura_page.dart';
import '../../../core/captura/roteiros.dart';
import '../../../core/di/injector.dart';
import '../../../core/domain/foto.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/texto.dart';
import '../../../core/widgets/comuns.dart';
import '../../../core/widgets/icone.dart';
import '../../../core/widgets/imagens.dart';
import '../domain/macros.dart';
import '../domain/refeicao.dart';
import '../domain/registro_refeicao.dart';
import 'comi_fora_page.dart';
import 'folhas_refeicao.dart';
import 'meta_card.dart';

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
      Deps.of(context).refeicoes.excluir(r);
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
    final deps = Deps.of(context);
    final c = deps.refeicoes;
    return ListenableBuilder(
      listenable: Listenable.merge([c, deps.alimentos]),
      builder: (context, _) => Tela(
        children: [
          Titulo(
            'Refeições',
            acao: BotaoEditar(
              editando: editando,
              onTap: () => setState(() => editando = !editando),
            ),
          ),
          const MetaCard(),
          for (final r in c.refeicoes) _cartao(r),
          Revelar(
            visivel: editando,
            child: Botao(
              'Nova refeição',
              icone: 'mais',
              onTap: () => folhaNovaRefeicao(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartao(Refeicao r) {
    final c = Deps.of(context).refeicoes;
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
                          TextSpan(text: '${r.percentualMeta}% da meta'),
                          if (extra > 0)
                            TextSpan(
                              text: ' · +$extra kcal treino',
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
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (filho, a) =>
                    ScaleTransition(scale: a, child: filho),
                child: !editando
                    ? Botao(
                        key: const ValueKey('concluir'),
                        concluida ? 'Concluída' : 'Concluir',
                        icone: 'ok',
                        compacto: true,
                        cor: concluida ? Cores.verde : Cores.verdeClaro,
                        corTexto: concluida ? Colors.white : Cores.verde,
                        onTap: () => concluida ? c.desfazer(r) : c.concluir(r),
                      )
                    : c.refeicoes.length > 1
                    ? Botao(
                        key: const ValueKey('excluir'),
                        confirmando == r.id ? 'Excluir?' : '',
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
            // concluída mostra o que foi comido; em edição, o plano atual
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
                      'Desfazer e voltar ao planejado',
                      onTap: () => c.desfazer(r),
                    )
                  : concluida
                  ? const SizedBox()
                  : BotaoTracejado(
                      'Comi fora',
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
                'Adicionar alimento',
                icone: 'mais',
                onTap: () => folhaAdicionarAlimento(context, r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabela(Refeicao r, List<RegistroItem> itens) {
    if (itens.isEmpty) return const Vazio('Nenhum alimento escolhido.');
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
        linha(const Text('ALIMENTO', style: cabecalho), [
          for (final t in ['PROT', 'CARB', 'GORD', 'KCAL'])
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
                  : () => folhaColheres(
                      context,
                      item.alimentoId!,
                      item.quantidade,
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
                        '${numero(item.quantidade)} ${item.unidade} ',
                        style: estiloSub,
                      ),
                      const Icone('colher', tamanho: 12, cor: Cores.verde),
                    ],
                  ),
                ],
              ),
            ),
            numeros(item.macros, const TextStyle(fontSize: 13)),
            acao: InkWell(
              onTap: () =>
                  Deps.of(context).refeicoes
                      .removerAlimento(r, item.alimentoId!),
              child: Semantics(
                label: 'Remover ${item.descricao}',
                child: const Text(
                  '×',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: Cores.vermelho, fontSize: 18),
                ),
              ),
            ),
          ),
        linha(
          const Text(
            'Total',
            style: TextStyle(fontWeight: FontWeight.w700, color: Cores.verde),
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
                const Chip(
                  label: Text('Comi fora'),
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
                  'P ${t.proteina.round()} g · C ${t.carbo.round()} g · G ${t.gordura.round()} g',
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
