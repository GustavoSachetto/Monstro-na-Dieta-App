/// Refeição planejada. A ligação com os alimentos é a tabela `refeicao_alimento`.
class Refeicao {
  const Refeicao({
    this.id,
    required this.usuarioId,
    required this.nome,
    required this.percentualMeta,
    required this.ordem,
    this.ativa = true,
    this.alimentos = const [],
  });

  final int? id;
  final int usuarioId;
  final String nome;
  final int percentualMeta;
  final int ordem;
  final bool ativa;
  final List<RefeicaoAlimento> alimentos;

  Refeicao copiar({int? percentualMeta}) => Refeicao(
    id: id,
    usuarioId: usuarioId,
    nome: nome,
    percentualMeta: percentualMeta ?? this.percentualMeta,
    ordem: ordem,
    ativa: ativa,
    alimentos: alimentos,
  );
}

class RefeicaoAlimento {
  const RefeicaoAlimento({
    required this.refeicaoId,
    required this.alimentoId,
    this.quantidade,
  });

  final int refeicaoId;
  final int alimentoId;

  /// Escolhida pelo usuário; nula quando o app calcula.
  final double? quantidade;
}
