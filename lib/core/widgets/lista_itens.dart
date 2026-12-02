import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/texto.dart';
import 'comuns.dart';
import 'icone.dart';
import 'imagens.dart';
import '../l10n/l10n.dart';

/// Linha compacta; ao tocar, mostra as fotos, o detalhe e a opção de excluir.
class ItemLista extends StatelessWidget {
  const ItemLista({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.imagens,
    required this.reserva,
    required this.onExcluir,
    this.onEditar,
    this.valor,
    this.unidadeValor,
    this.selos,
    this.detalhe,
  });

  final String titulo, subtitulo;
  final List<Imagem> imagens;
  final Widget reserva;
  final VoidCallback onExcluir;

  /// Sem ele, o item só pode ser excluído.
  final VoidCallback? onEditar;
  final String? valor, unidadeValor, detalhe;
  final Widget? selos;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      // mesma borda dos cartões de seção, sem sombra
      border: Border.all(color: Cores.borda),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Material(
      color: Colors.transparent,
      // o realce do toque segue o canto arredondado do cartão
      borderRadius: BorderRadius.circular(13),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          showTrailingIcon: valor != null,
          trailing: valor == null
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      valor!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Cores.verde,
                      ),
                    ),
                    Text(
                      unidadeValor ?? '',
                      style: const TextStyle(fontSize: 11, color: Cores.cinza),
                    ),
                  ],
                ),
          leading: GestureDetector(
            onTap: imagens.isEmpty ? null : () => abrirVisor(context, imagens),
            child: Avatar(imagem: imagens.firstOrNull, reserva: reserva),
          ),
          title: Text(
            titulo,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitulo, style: estiloSub),
              ?selos,
            ],
          ),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(detalhe ?? '', style: estiloSub)),
                if (onEditar != null)
                  TextButton.icon(
                    onPressed: onEditar,
                    icon: const Icone('lapis', tamanho: 16, cor: Cores.verde),
                    label: Text(
                      context.l10n.editar,
                      style: const TextStyle(color: Cores.verde),
                    ),
                  ),
                TextButton.icon(
                  onPressed: onExcluir,
                  icon: const Icone('lixo', tamanho: 16, cor: Cores.vermelho),
                  label: Text(
                    context.l10n.excluir,
                    style: const TextStyle(color: Cores.vermelho),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Campo de busca que ignora acentos.
class Busca extends StatelessWidget {
  const Busca({super.key, required this.dica, required this.onChanged});
  final String dica;
  final ValueChanged<String> onChanged;

  static bool combina(String nome, String termo) =>
      semAcento(nome).contains(semAcento(termo.trim()));

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      onChanged: onChanged,
      decoration: InputDecoration(hintText: dica),
    ),
  );
}
