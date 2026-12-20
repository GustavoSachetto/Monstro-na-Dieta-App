import '../../domain/entity/dia.dart';

class DiaModel {
  final int id;
  final int usuarioId;
  final String data;
  final int refeicoesPrevistas;
  final int kcalGastaTreino;

  const DiaModel({
    required this.id,
    required this.usuarioId,
    required this.data,
    required this.refeicoesPrevistas,
    required this.kcalGastaTreino,
  });

  factory DiaModel.fromMap(Map<String, Object?> l) => DiaModel(
    id: l['id'] as int,
    usuarioId: l['usuario_id'] as int,
    data: l['data'] as String,
    refeicoesPrevistas: l['refeicoes_previstas'] as int,
    kcalGastaTreino: l['kcal_gasta_treino'] as int,
  );

  Dia toEntity() => Dia(
    id: id,
    usuarioId: usuarioId,
    data: data,
    refeicoesPrevistas: refeicoesPrevistas,
    kcalGastaTreino: kcalGastaTreino,
  );
}

class ResumoDiaModel {
  final String data;
  final int concluidas;
  final int previstas;
  final int kcalTreino;

  const ResumoDiaModel({
    required this.data,
    required this.concluidas,
    required this.previstas,
    required this.kcalTreino,
  });

  factory ResumoDiaModel.fromMap(Map<String, Object?> l) => ResumoDiaModel(
    data: l['data'] as String,
    concluidas: l['n'] as int,
    previstas: l['refeicoes_previstas'] as int,
    kcalTreino: l['kcal_gasta_treino'] as int,
  );

  ResumoDia toEntity() => ResumoDia(
    data: data,
    concluidas: concluidas,
    previstas: previstas,
    kcalTreino: kcalTreino,
  );
}
