import 'dart:convert';

import '../../../../core/ui/l10n/l10n.dart';

enum StatusAcao { pendente, aplicada, cancelada, falhou, desfeita }

class ItemProposta {
  const ItemProposta({
    required this.tipo,
    required this.titulo,
    required this.detalhe,
    required this.argumentos,
  });

  factory ItemProposta.deMapa(Map<Object?, Object?> m) => ItemProposta(
    tipo: m['tipo'] as String,
    titulo: '${m['titulo'] ?? ''}',
    detalhe: '${m['detalhe'] ?? ''}',
    argumentos: (m['argumentos'] as Map?)?.cast<String, Object?>() ?? const {},
  );

  final String tipo;
  final String titulo, detalhe;
  final Map<String, Object?> argumentos;

  Map<String, Object?> paraMapa() => {
    'tipo': tipo,
    'titulo': titulo,
    'detalhe': detalhe,
    'argumentos': argumentos,
  };
}

class AcaoProposta {
  const AcaoProposta({
    this.id,
    this.mensagemId,
    required this.tipo,
    required this.parametros,
    this.status = StatusAcao.pendente,
    this.respondidaEm,
    this.desfazer = const [],
  });

  factory AcaoProposta.de(List<ItemProposta> itens) {
    final unico = itens.length == 1 ? itens.first : null;
    return AcaoProposta(
      tipo: unico?.tipo ?? 'lote',
      parametros: {
        'titulo': unico?.titulo ?? textos.mudancas(itens.length),
        'detalhe': unico?.detalhe ?? itens.map((i) => i.titulo).join(' · '),
        'itens': [for (final i in itens) i.paraMapa()],
      },
    );
  }

  final int? id;
  final int? mensagemId;
  final String tipo;
  final Map<String, Object?> parametros;
  final StatusAcao status;
  final DateTime? respondidaEm;
  final List<String> desfazer;

  String get titulo => '${parametros['titulo'] ?? ''}';

  String get detalhe => '${parametros['detalhe'] ?? ''}';

  String get descricaoParaModelo =>
      itens.map((i) => '${i.tipo} ${jsonEncode(i.argumentos)}').join(' | ');

  List<ItemProposta> get itens {
    final lista = parametros['itens'];
    if (lista is List) {
      return [for (final m in lista) ItemProposta.deMapa(m as Map)];
    }
    return [
      ItemProposta.deMapa({...parametros, 'tipo': tipo}),
    ];
  }
}
