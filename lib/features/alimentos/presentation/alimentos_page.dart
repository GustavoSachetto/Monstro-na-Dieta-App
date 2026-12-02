import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/responsivo.dart';
import '../../../core/captura/captura_page.dart';
import '../../../core/captura/roteiros.dart';
import '../../../core/di/injector.dart';
import '../../../core/utils/texto.dart';
import '../../../core/widgets/comuns.dart';
import '../../tutorial/presentation/alvo_do_guia.dart';
import '../../../core/widgets/imagens.dart';
import '../../../core/widgets/lista_itens.dart';
import '../domain/alimento.dart';
import 'novo_alimento_page.dart';
import '../../../core/l10n/l10n.dart';

class AlimentosPage extends StatefulWidget {
  const AlimentosPage({super.key});

  @override
  State<AlimentosPage> createState() => _AlimentosPageState();
}

class _AlimentosPageState extends State<AlimentosPage> {
  var termo = '';

  Future<void> _novo() async {
    final navegador = Navigator.of(context);
    // sem internet, o cadastro é só o formulário
    final FotosCapturadas? fotos = Deps.of(context).semInternet
        ? const {}
        : await capturar(context, Roteiro.alimento);
    if (fotos == null) return;
    await navegador.push(
      MaterialPageRoute<void>(builder: (_) => NovoAlimentoPage(fotos)),
    );
  }

  String _volume(Alimento a) {
    if (a.volumeReferencia <= 0) return textos.semMedidas;
    final dimensoes = a.unidade == Unidade.ml || a.comprimento == null
        ? ''
        : '${numero(a.comprimento!)} × ${numero(a.largura!)} × ${numero(a.altura!)} cm ≈ ';
    return '$dimensoes${numero(a.volumeReferencia)} ml';
  }

  @override
  Widget build(BuildContext context) {
    final c = Deps.of(context).alimentos;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final itens = c.ativos
            .where((a) => Busca.combina(a.nome, termo))
            .toList();
        return Tela(
          larga: true,
          children: [
            Titulo(context.l10n.alimentos),
            Busca(
              dica: context.l10n.buscarAlimento,
              onChanged: (t) => setState(() => termo = t),
            ),
            AlvoDoGuia(
              'novo',
              child: Botao(
                context.l10n.novoAlimento,
                icone: 'mais',
                onTap: _novo,
              ),
            ),
            const SizedBox(height: 10),
            if (itens.isEmpty) Vazio(context.l10n.nenhumAlimentoEncontrado),
            Grade(
              children: [
                for (final a in itens)
                  ItemLista(
                    key: ValueKey(a.id),
                    titulo: a.nome,
                    subtitulo: '${numero(a.qtdReferencia)} ${a.unidade.rotulo}',
                    selos: SelosMacros(
                      p: numero(a.proteina),
                      c: numero(a.carbo),
                      g: numero(a.gordura),
                    ),
                    valor: '${a.kcal.round()}',
                    unidadeValor: 'kcal',
                    imagens: imagensDe(a.fotos, a.nome),
                    reserva: Text(
                      a.nome.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    detalhe: _volume(a),
                    onEditar: () => abrirFolha<void>(
                      context,
                      context.l10n.editarAlimento,
                      (_) => NovoAlimentoPage.editar(a),
                    ),
                    onExcluir: () => c.excluir(a.id!),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
