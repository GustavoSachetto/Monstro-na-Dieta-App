import 'package:material_ui/material_ui.dart';

import '../../../core/captura/captura_page.dart';
import '../../../core/captura/roteiros.dart';
import '../../../core/di/injector.dart';
import '../../../core/domain/foto.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/datas.dart';
import '../../../core/widgets/comuns.dart';
import '../../tutorial/presentation/alvo_do_guia.dart';
import '../../../core/widgets/icone.dart';
import '../../../core/widgets/imagens.dart';
import '../../../core/widgets/lista_itens.dart';
import '../domain/exercicio.dart';
import 'folhas_treino.dart';
import 'nova_maquina_page.dart';
import 'treino_controller.dart';
import 'widgets/demonstracao.dart';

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
    // sem foto, o formulário vem em branco
    final foto = fotos[FinalidadeFoto.capa]?.firstOrNull;
    await navegador.push(
      MaterialPageRoute<void>(builder: (_) => NovaMaquinaPage(foto)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deps = Deps.of(context);
    final c = deps.treino;
    return ListenableBuilder(
      listenable: Listenable.merge([c, deps.refeicoes, deps.conexao]),
      builder: (context, _) => Tela(
        children: [
          Titulo(
            'Treino',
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
              const OpcaoAlternador(false, 'Meu treino'),
              OpcaoAlternador(true, 'Máquinas', contador: c.maquinas.length),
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

  List<Widget> _maquinas(TreinoController c) => [
    if (Deps.of(context).semInternet)
      Botao(
        'Nova máquina',
        icone: 'mais',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NovaMaquinaPage(null)),
        ),
      )
    else
      Botao('Fotografar máquina', icone: 'camera', onTap: _fotografarMaquina),
    const SizedBox(height: 10),
    if (c.maquinas.isEmpty) const Vazio('Nenhuma máquina no catálogo.'),
    for (final m in c.maquinas)
      ItemLista(
        key: ValueKey(m.id),
        titulo: m.nome,
        subtitulo: m.grupo.nome,
        imagens: imagensDe(m.fotos, m.nome, maquina: true),
        reserva: const Icone('haltere', cor: Cores.verde),
        onExcluir: () => c.excluirMaquina(m.id!),
      ),
  ];

  List<Widget> _meuTreino(TreinoController c) {
    final fila = c.fila;
    final visiveis = c.visiveis;
    final feitos = visiveis.where((e) => c.feitosHoje.contains(e.id)).length;
    final registros = Deps.of(context).refeicoes.resumos
        .where((d) => d.kcalTreino > 0);
    return [
      Revelar(
        visivel: editando,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Botao.claro(
            'Modelo de treino: ${c.modelo.keys.join()} · Ajustar',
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
              OpcaoAlternador(l, fila.length > 3 ? l : 'Treino $l'),
          ],
          onChanged: c.selecionar,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            'Treino ${c.selecionada}: ${c.treinoAberto!.grupos.map((g) => g.nome).join(' · ')}',
            textAlign: TextAlign.center,
            style: estiloSub,
          ),
        ),
      ],
      Cartao(
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Exercícios de hoje',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  '$feitos de ${visiveis.length} concluídos',
                  style: estiloSub,
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: visiveis.isEmpty ? 0 : feitos / visiveis.length,
              minHeight: 8,
              backgroundColor: Cores.borda,
              borderRadius: BorderRadius.circular(8),
            ),
            if (visiveis.isEmpty)
              const Vazio('Toque em Editar para adicionar.'),
            for (final e in visiveis) _exercicio(c, e),
            Revelar(
              visivel: editando,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Botao.claro(
                  'Adicionar exercício',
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
                  d.data == chaveHoje() ? 'Hoje' : porExtenso(d.data),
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

  Widget _exercicio(TreinoController c, Exercicio e) {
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
                    tooltip: 'Excluir ${e.nome}',
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFFDECEB),
                    ),
                    onPressed: () => c.excluirExercicio(e.id!),
                    icon: const Icone('lixo', cor: Cores.vermelho),
                  )
                : IconButton.filled(
                    key: const ValueKey('marcar'),
                    tooltip: 'Concluir ${e.nome}',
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
