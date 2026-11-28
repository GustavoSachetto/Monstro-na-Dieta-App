import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/responsivo.dart';
import '../../../core/captura/captura_page.dart';
import '../../../core/captura/roteiros.dart';
import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/texto.dart';
import '../../../core/widgets/comuns.dart';
import '../../tutorial/presentation/alvo_do_guia.dart';
import '../../../core/widgets/icone.dart';
import '../../../core/widgets/imagens.dart';
import '../../../core/widgets/lista_itens.dart';
import '../domain/utensilio.dart';
import 'novo_utensilio_page.dart';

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
    final FotosCapturadas? fotos = Deps.of(context).semInternet
        ? const {}
        : await capturar(context, roteiro);
    if (fotos == null) return;
    await navegador.push(
      MaterialPageRoute<void>(builder: (_) => NovoUtensilioPage(tipo, fotos)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Deps.of(context).utensilios;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final colher = c.visivel == TipoUtensilio.colher;
        final itens = c
            .doTipo(c.visivel)
            .where((u) => Busca.combina(u.nome, termo))
            .toList();
        return Tela(
          larga: true,
          children: [
            const Titulo('Utensílios'),
            Alternador<TipoUtensilio>(
              valor: c.visivel,
              opcoes: [
                OpcaoAlternador(
                  TipoUtensilio.recipiente,
                  'Recipientes',
                  icone: 'recipiente',
                  contador: c.doTipo(TipoUtensilio.recipiente).length,
                ),
                OpcaoAlternador(
                  TipoUtensilio.colher,
                  'Colheres',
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
              dica: colher ? 'Buscar colher' : 'Buscar recipiente',
              onChanged: (t) => setState(() => termo = t),
            ),
            AlvoDoGuia(
              'novo',
              child: Botao(
                colher ? 'Nova colher' : 'Novo recipiente',
                icone: 'mais',
                onTap: () => _novo(c.visivel),
              ),
            ),
            const SizedBox(height: 10),
            if (itens.isEmpty) const Vazio('Nada encontrado.'),
            Grade(
              children: [
                for (final u in itens)
                  ItemLista(
                    key: ValueKey(u.id),
                    titulo: u.nome,
                    subtitulo: u.comprimento <= 0
                        ? 'Sem medidas'
                        : '${numero(u.comprimento)} × ${numero(u.largura)} × ${numero(u.altura)} cm',
                    valor: numero(u.capacidadeMl),
                    unidadeValor: 'ml',
                    imagens: imagensDe(u.fotos, u.nome),
                    reserva: Icone(
                      colher ? 'colher' : 'recipiente',
                      cor: Cores.verde,
                    ),
                    detalhe: '${numero(u.capacidadeMl)} g de água',
                    onEditar: () => abrirFolha<void>(
                      context,
                      colher ? 'Editar colher' : 'Editar recipiente',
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
