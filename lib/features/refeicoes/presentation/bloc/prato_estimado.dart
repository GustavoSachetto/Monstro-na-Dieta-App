import 'dart:math';

import '../../domain/entity/macros.dart';
import '../../../../core/ui/l10n/l10n.dart';

/// Item de um prato comido fora. Valores por 100 g.
class ItemPrato {
  ItemPrato(this.nome, this.quantidade, this.por100g)
    : estimado = quantidade,
      _base = quantidade;

  final String nome;
  final Macros por100g;
  final int estimado;
  int quantidade;
  int _base;

  Macros get macros => por100g * (quantidade / 100);
}

/// Enquanto não há IA, a foto sempre devolve este exemplo (prato mineiro).
class PratoEstimado {
  PratoEstimado.exemplo()
    : itens = [
        ItemPrato(
          textos.pratoTutu,
          150,
          const Macros(kcal: 130, proteina: 6, carbo: 18, gordura: 4),
        ),
        ItemPrato(
          textos.pratoOvo,
          50,
          const Macros(kcal: 196, proteina: 13.6, carbo: 0.8, gordura: 15),
        ),
        ItemPrato(
          textos.pratoCouve,
          60,
          const Macros(kcal: 90, proteina: 3, carbo: 8, gordura: 6),
        ),
        ItemPrato(
          textos.pratoLinguica,
          100,
          const Macros(kcal: 300, proteina: 16, carbo: 1, gordura: 26),
        ),
        ItemPrato(
          textos.pratoCostelinha,
          130,
          const Macros(kcal: 290, proteina: 25, gordura: 21),
        ),
        ItemPrato(
          textos.pratoTorresmo,
          70,
          const Macros(kcal: 540, proteina: 27, gordura: 48),
        ),
        ItemPrato(
          textos.pratoMandioca,
          90,
          const Macros(kcal: 300, proteina: 2, carbo: 40, gordura: 15),
        ),
      ];

  final List<ItemPrato> itens;

  /// Peso informado da balança; 0 = não informado.
  int pesoInformado = 0;

  int get pesoTotal => itens.fold(0, (t, i) => t + i.quantidade);
  Macros get total => Macros.somar(itens.map((i) => i.macros));

  void informarPeso(int gramas) {
    pesoInformado = gramas.clamp(0, 5000);
    if (pesoInformado > 0) _repartir(itens, pesoInformado);
  }

  /// Com o peso fixo, os outros itens cedem ou ganham o que este mudou.
  void ajustar(ItemPrato item, int delta) {
    if (pesoInformado > 0) {
      final outros = itens.where((i) => i != item).toList();
      final todosZerados = outros.every((i) => i.quantidade == 0);
      item.quantidade = (item.quantidade + delta).clamp(0, pesoInformado);
      for (final o in outros) {
        o._base = todosZerados ? o.estimado : o.quantidade;
      }
      _repartir(outros, pesoInformado - item.quantidade);
    } else {
      item.quantidade = max(0, item.quantidade + delta);
    }
    for (final i in itens) {
      i._base = i.quantidade;
    }
  }

  /// Divide um peso mantendo a proporção, com soma exata em gramas inteiros.
  static void _repartir(List<ItemPrato> itens, int peso) {
    final soma = itens.fold(0, (t, i) => t + i._base);
    if (soma == 0) return;
    for (final i in itens) {
      i.quantidade = (i._base * peso / soma).round();
    }
    final maior = itens.reduce((a, b) => b.quantidade > a.quantidade ? b : a);
    maior.quantidade += peso - itens.fold(0, (t, i) => t + i.quantidade);
  }
}
