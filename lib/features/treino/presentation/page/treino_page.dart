import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../refeicoes/presentation/bloc/refeicoes_bloc.dart';
import '../../../abertura/presentation/bloc/conexao_bloc.dart';
import '../../../../core/ui/l10n/formatadores.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/responsivo.dart';
import '../../../../core/ui/captura/captura_page.dart';
import '../../../../core/ui/captura/roteiros.dart';
import '../../../foto/domain/entity/foto.dart';
import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/utils/datas.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../../tutorial/presentation/widget/alvo_do_guia.dart';
import '../../../../core/ui/widgets/icone.dart';
import '../../../../core/ui/widgets/imagens.dart';
import '../../../../core/ui/widgets/lista_itens.dart';
import '../../domain/entity/exercicio.dart';
import '../widget/folhas_treino.dart';
import 'nova_maquina_page.dart';
import '../bloc/treino_bloc.dart';
import '../widget/demonstracao.dart';
import '../../../../core/ui/l10n/l10n.dart';

class TreinoPage extends StatefulWidget {
  const TreinoPage({super.key});

  @override
  State<TreinoPage> createState() => _TreinoPageState();
}

class _TreinoPageState extends State<TreinoPage> {
  var editando = false;

  Future<void> _fotografarMaquina() async {
    final navegador = Navigator.of(context);
    final fotos = await capturar(context, Roteiro.maquina);
    if (fotos == null) return;
    final foto = fotos[FinalidadeFoto.capa]?.firstOrNull;
    await navegador.push(
      MaterialPageRoute<void>(builder: (_) => NovaMaquinaPage(foto)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TreinoBloc>();
    context.watch<RefeicoesBloc>();
    context.watch<ConexaoBloc>();
    return Builder(
      builder: (context) => Tela(
        larga: true,
        children: [
          Titulo(
            context.l10n.treino,
            acao: c.vendoMaquinas
                ? null
                : AlvoDoGuia(
                    'editar',
                    child: BotaoEditar(
                      editando: editando,
                      onTap: () => setState(() => editando = !editando),
                    ),
                  ),
          ),
          Alternador<bool>(
            valor: c.vendoMaquinas,
            opcoes: [
              OpcaoAlternador(false, context.l10n.meuTreino),
              OpcaoAlternador(
                true,
                context.l10n.maquinas,
                contador: c.maquinas.length,
              ),
            ],
            onChanged: (v) {
              editando = false;
              c.ver(maquinas: v);
            },
          ),
          if (c.vendoMaquinas) ..._maquinas(c) else ..._meuTreino(c),
        ],
      ),
    );
  }

  List<Widget> _maquinas(TreinoBloc c) => [
    if (context.read<ConexaoBloc>().semInternet)
      Botao(
        context.l10n.novaMaquina,
        icone: 'mais',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NovaMaquinaPage(null)),
        ),
      )
    else
      Botao(
        context.l10n.fotografarMaquina,
        icone: 'camera',
        onTap: _fotografarMaquina,
      ),
    const SizedBox(height: 10),
    if (c.maquinas.isEmpty) Vazio(context.l10n.nenhumaMaquina),
    Grade(
      children: [
        for (final m in c.maquinas)
          ItemLista(
            key: ValueKey(m.id),
            titulo: m.nome,
            subtitulo: nomeDoGrupo(m.grupo.nome),
            imagens: imagensDe(m.fotos, m.nome, maquina: true),
            reserva: const Icone('haltere', cor: Cores.verde),
            onExcluir: () => c.excluirMaquina(m.id!),
          ),
      ],
    ),
  ];

  List<Widget> _meuTreino(TreinoBloc c) {
    final fila = c.fila;
    final visiveis = c.visiveis;
    final feitos = visiveis.where((e) => c.feitosHoje.contains(e.id)).length;
    final registros = context.read<RefeicoesBloc>().resumos.where(
      (d) => d.kcalTreino > 0,
    );
    return [
      Revelar(
        visivel: editando,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Botao.claro(
            context.l10n.modeloAjustar(c.modelo.keys.join()),
            icone: 'lapis',
            onTap: () => folhaModelo(context),
          ),
        ),
      ),
      if (fila.isNotEmpty) ...[
        Alternador<String>(
          valor: c.selecionada,
          opcoes: [
            for (final l in fila)
              OpcaoAlternador(
                l,
                fila.length > 3 ? l : context.l10n.treinoLetra(l),
              ),
          ],
          onChanged: c.selecionar,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            '${context.l10n.treinoLetra(c.selecionada!)}: ${c.treinoAberto!.grupos.map((g) => nomeDoGrupo(g.nome)).join(' · ')}',
            textAlign: TextAlign.center,
            style: estiloSub,
          ),
        ),
      ],
      Cartao(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                context.l10n.feitosDe(feitos, visiveis.length),
                style: estiloSub,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: visiveis.isEmpty ? 0 : feitos / visiveis.length,
              minHeight: 8,
              backgroundColor: Cores.borda,
              borderRadius: BorderRadius.circular(8),
            ),
            if (visiveis.isEmpty) Vazio(context.l10n.toqueEditar),
            Grade(children: [for (final e in visiveis) _exercicio(c, e)]),
            Revelar(
              visivel: editando,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Botao.claro(
                  context.l10n.adicionarExercicio,
                  icone: 'mais',
                  onTap: () => folhaExercicio(context),
                ),
              ),
            ),
          ],
        ),
      ),
      for (final d in registros)
        Cartao(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  d.data == chaveHoje()
                      ? context.l10n.hoje
                      : porExtenso(d.data),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '+${d.kcalTreino} kcal',
                style: const TextStyle(
                  color: Cores.laranjaEscuro,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
    ];
  }

  Widget _exercicio(TreinoBloc c, Exercicio e) {
    final feito = c.feitosHoje.contains(e.id);
    return Padding(
      key: ValueKey(e.id),
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Opacity(
            opacity: feito ? .5 : 1,
            child: temDemonstracao(e.nome)
                ? GestureDetector(
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (_) => Dialog(
                        backgroundColor: Colors.transparent,
                        child: Demonstracao(e.nome, tamanho: 320),
                      ),
                    ),
                    child: Demonstracao(e.nome),
                  )
                : const Avatar(
                    tamanho: 60,
                    reserva: Icone('haltere', cor: Cores.cinza),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.nome,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    decoration: feito ? TextDecoration.lineThrough : null,
                    color: feito ? Cores.cinza : Cores.texto,
                  ),
                ),
                Text(e.repeticao, style: estiloSub),
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (filho, a) =>
                ScaleTransition(scale: a, child: filho),
            child: editando
                ? IconButton.filledTonal(
                    key: const ValueKey('excluir'),
                    tooltip: context.l10n.excluirNome(e.nome),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFFDECEB),
                    ),
                    onPressed: () => c.excluirExercicio(e.id!),
                    icon: const Icone('lixo', cor: Cores.vermelho),
                  )
                : IconButton.filled(
                    key: const ValueKey('marcar'),
                    tooltip: context.l10n.concluirNome(e.nome),
                    style: IconButton.styleFrom(
                      backgroundColor: feito ? Cores.verde : Cores.verdeClaro,
                    ),
                    onPressed: () => c.marcar(e),
                    icon: Icone('ok', cor: feito ? Colors.white : Cores.verde),
                  ),
          ),
        ],
      ),
    );
  }
}
