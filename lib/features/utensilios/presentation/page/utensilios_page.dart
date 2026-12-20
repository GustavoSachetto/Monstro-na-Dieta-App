import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/utensilios_bloc.dart';
import '../../../abertura/presentation/bloc/conexao_bloc.dart';
import '../../../../core/ui/l10n/formatadores.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/responsivo.dart';
import '../../../../core/ui/captura/captura_page.dart';
import '../../../../core/ui/captura/roteiros.dart';
import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../../tutorial/presentation/widget/alvo_do_guia.dart';
import '../../../../core/ui/widgets/icone.dart';
import '../../../../core/ui/widgets/imagens.dart';
import '../../../../core/ui/widgets/lista_itens.dart';
import '../../domain/entity/utensilio.dart';
import 'novo_utensilio_page.dart';
import '../../../../core/ui/l10n/l10n.dart';

class UtensiliosPage extends StatefulWidget {
  const UtensiliosPage({super.key});

  @override
  State<UtensiliosPage> createState() => _UtensiliosPageState();
}

class _UtensiliosPageState extends State<UtensiliosPage> {
  var termo = '';

  /// "Novo" vai direto para o passo a passo das fotos.
  Future<void> _novo(TipoUtensilio tipo) async {
    final navegador = Navigator.of(context);
    final roteiro = tipo == TipoUtensilio.colher
        ? Roteiro.colher
        : Roteiro.recipiente;
    final FotosCapturadas? fotos = context.read<ConexaoBloc>().semInternet
        ? const {}
        : await capturar(context, roteiro);
    if (fotos == null) return;
    await navegador.push(
      MaterialPageRoute<void>(builder: (_) => NovoUtensilioPage(tipo, fotos)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<UtensiliosBloc>();
    return Builder(
      builder: (context) {
        final colher = c.visivel == TipoUtensilio.colher;
        final itens = c
            .doTipo(c.visivel)
            .where((u) => Busca.combina(u.nome, termo))
            .toList();
        return Tela(
          larga: true,
          children: [
            Titulo(context.l10n.utensilios),
            Alternador<TipoUtensilio>(
              valor: c.visivel,
              opcoes: [
                OpcaoAlternador(
                  TipoUtensilio.recipiente,
                  context.l10n.recipientes,
                  icone: 'recipiente',
                  contador: c.doTipo(TipoUtensilio.recipiente).length,
                ),
                OpcaoAlternador(
                  TipoUtensilio.colher,
                  context.l10n.colheres,
                  icone: 'colher',
                  contador: c.doTipo(TipoUtensilio.colher).length,
                ),
              ],
              onChanged: (t) {
                termo = '';
                c.ver(t);
              },
            ),
            Busca(
              key: ValueKey(c.visivel),
              dica: colher
                  ? context.l10n.buscarColher
                  : context.l10n.buscarRecipiente,
              onChanged: (t) => setState(() => termo = t),
            ),
            AlvoDoGuia(
              'novo',
              child: Botao(
                colher ? context.l10n.novaColher : context.l10n.novoRecipiente,
                icone: 'mais',
                onTap: () => _novo(c.visivel),
              ),
            ),
            const SizedBox(height: 10),
            if (itens.isEmpty) Vazio(context.l10n.nadaEncontrado),
            Grade(
              children: [
                for (final u in itens)
                  ItemLista(
                    key: ValueKey(u.id),
                    titulo: u.nome,
                    subtitulo: u.comprimento <= 0
                        ? context.l10n.semMedidas
                        : '${numero(u.comprimento)} × ${numero(u.largura)} × ${numero(u.altura)} cm',
                    valor: numero(u.capacidadeMl),
                    unidadeValor: 'ml',
                    imagens: imagensDe(u.fotos, u.nome),
                    reserva: Icone(
                      colher ? 'colher' : 'recipiente',
                      cor: Cores.verde,
                    ),
                    detalhe: context.l10n.gramasDeAgua(numero(u.capacidadeMl)),
                    onEditar: () => abrirFolha<void>(
                      context,
                      colher
                          ? context.l10n.editarColher
                          : context.l10n.editarRecipiente,
                      (_) => NovoUtensilioPage.editar(u),
                    ),
                    onExcluir: () => c.excluir(u.id!),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
