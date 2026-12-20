import '../../domain/entity/avaliacao.dart';

class AvaliacaoModel {
  final int? id;
  final int usuarioId;
  final String data;
  final double alturaCm, pesoKg;

  const AvaliacaoModel({
    this.id,
    required this.usuarioId,
    required this.data,
    required this.alturaCm,
    required this.pesoKg,
  });

  factory AvaliacaoModel.fromMap(Map<String, Object?> l) => AvaliacaoModel(
    id: l['id'] as int,
    usuarioId: l['usuario_id'] as int,
    data: l['data'] as String,
    alturaCm: (l['altura_cm'] as num).toDouble(),
    pesoKg: (l['peso_kg'] as num).toDouble(),
  );

  Map<String, Object?> toMap() => {
    'usuario_id': usuarioId,
    'data': data,
    'altura_cm': alturaCm,
    'peso_kg': pesoKg,
  };

  Avaliacao toEntity() => Avaliacao(
    id: id,
    usuarioId: usuarioId,
    data: data,
    alturaCm: alturaCm,
    pesoKg: pesoKg,
  );

  factory AvaliacaoModel.fromEntity(Avaliacao e) => AvaliacaoModel(
    id: e.id,
    usuarioId: e.usuarioId,
    data: e.data,
    alturaCm: e.alturaCm,
    pesoKg: e.pesoKg,
  );
}
