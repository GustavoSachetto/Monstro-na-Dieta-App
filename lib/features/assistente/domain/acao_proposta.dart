import '../../../core/l10n/l10n.dart';

enum StatusAcao { pendente, aplicada, cancelada, falhou, desfeita }

/// Uma das mudanças de uma proposta: a ferramenta e com que argumentos.
class ItemProposta {
  const ItemProposta({
    required this.tipo,
    required this.titulo,
    required this.detalhe,
    required this.argumentos,
  });

  factory ItemProposta.deMapa(Map<Object?, Object?> m) => ItemProposta(
    tipo: m['tipo'] as String,
    titulo: m['titulo'] as String? ?? '',
    detalhe: m['detalhe'] as String? ?? '',
    argumentos: (m['argumentos'] as Map?)?.cast<String, Object?>() ?? const {},
  );

  final String tipo, titulo, detalhe;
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

  /// Junta as mudanças de uma resposta em um cartão só.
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

  /// Nome da ferramenta, ou `lote` quando são várias mudanças.
  final String tipo;
  final Map<String, Object?> parametros;
  final StatusAcao status;
  final DateTime? respondidaEm;

  /// Registro, opaco para o domínio, que reverte a aplicação.
  final List<String> desfazer;

  String get titulo => parametros['titulo'] as String? ?? '';
  String get detalhe => parametros['detalhe'] as String? ?? '';

  List<ItemProposta> get itens {
    final lista = parametros['itens'];
    if (lista is List) {
      return [for (final m in lista) ItemProposta.deMapa(m as Map)];
    }
    // propostas gravadas antes do agrupamento
    return [
      ItemProposta.deMapa({...parametros, 'tipo': tipo}),
    ];
  }
}
