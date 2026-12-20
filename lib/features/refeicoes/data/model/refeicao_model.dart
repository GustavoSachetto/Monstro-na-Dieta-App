import '../../domain/entity/refeicao.dart';

class RefeicaoAlimentoModel {
  final int refeicaoId;
  final int alimentoId;
  final double? quantidade;

  const RefeicaoAlimentoModel({
    required this.refeicaoId,
    required this.alimentoId,
    this.quantidade,
  });

  factory RefeicaoAlimentoModel.fromMap(Map<String, Object?> x) =>
      RefeicaoAlimentoModel(
        refeicaoId: x['refeicao_id'] as int,
        alimentoId: x['alimento_id'] as int,
        quantidade: (x['quantidade'] as num?)?.toDouble(),
      );

  RefeicaoAlimento toEntity() => RefeicaoAlimento(
    refeicaoId: refeicaoId,
    alimentoId: alimentoId,
    quantidade: quantidade,
  );

  factory RefeicaoAlimentoModel.fromEntity(RefeicaoAlimento e) =>
      RefeicaoAlimentoModel(
        refeicaoId: e.refeicaoId,
        alimentoId: e.alimentoId,
        quantidade: e.quantidade,
      );
}

class RefeicaoModel {
  final int? id;
  final int usuarioId;
  final String nome;
  final int percentualMeta;
  final int ordem;
  final bool ativa;
  final List<RefeicaoAlimentoModel> alimentos;

  const RefeicaoModel({
    this.id,
    required this.usuarioId,
    required this.nome,
    required this.percentualMeta,
    required this.ordem,
    this.ativa = true,
    this.alimentos = const [],
  });

  factory RefeicaoModel.fromMap(
    Map<String, Object?> l, {
    List<RefeicaoAlimentoModel> alimentos = const [],
  }) => RefeicaoModel(
    id: l['id'] as int,
    usuarioId: l['usuario_id'] as int,
    nome: l['nome'] as String,
    percentualMeta: l['percentual_meta'] as int,
    ordem: l['ordem'] as int,
    alimentos: alimentos,
  );

  Map<String, Object?> toMap() => {
    'usuario_id': usuarioId,
    'nome': nome,
    'percentual_meta': percentualMeta,
    'ordem': ordem,
  };

  Refeicao toEntity() => Refeicao(
    id: id,
    usuarioId: usuarioId,
    nome: nome,
    percentualMeta: percentualMeta,
    ordem: ordem,
    ativa: ativa,
    alimentos: [for (final a in alimentos) a.toEntity()],
  );

  factory RefeicaoModel.fromEntity(Refeicao e) => RefeicaoModel(
    id: e.id,
    usuarioId: e.usuarioId,
    nome: e.nome,
    percentualMeta: e.percentualMeta,
    ordem: e.ordem,
    ativa: e.ativa,
    alimentos: [
      for (final a in e.alimentos) RefeicaoAlimentoModel.fromEntity(a),
    ],
  );
}
