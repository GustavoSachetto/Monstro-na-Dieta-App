import '../../../foto/data/model/foto_model.dart';
import '../../domain/entity/exercicio.dart';
import '../../domain/entity/grupo_muscular.dart';
import '../../domain/entity/maquina.dart';
import '../../domain/entity/plano_treino.dart';

class GrupoMuscularModel {
  final int id;
  final String nome;

  const GrupoMuscularModel({required this.id, required this.nome});

  factory GrupoMuscularModel.fromMap(Map<String, Object?> l) =>
      GrupoMuscularModel(id: l['id'] as int, nome: l['nome'] as String);

  GrupoMuscular toEntity() => GrupoMuscular(id: id, nome: nome);
}

class MaquinaModel {
  final int? id;
  final int usuarioId;
  final int grupoId;
  final String nome;
  final List<FotoModel> fotos;

  const MaquinaModel({
    this.id,
    required this.usuarioId,
    required this.grupoId,
    required this.nome,
    this.fotos = const [],
  });

  factory MaquinaModel.fromMap(
    Map<String, Object?> l, {
    List<FotoModel> fotos = const [],
  }) => MaquinaModel(
    id: l['id'] as int,
    usuarioId: l['usuario_id'] as int,
    grupoId: l['grupo_muscular_id'] as int,
    nome: l['nome'] as String,
    fotos: fotos,
  );

  Map<String, Object?> toMap() => {
    'usuario_id': usuarioId,
    'grupo_muscular_id': grupoId,
    'nome': nome,
  };

  Maquina toEntity(GrupoMuscular grupo) => Maquina(
    id: id,
    usuarioId: usuarioId,
    grupo: grupo,
    nome: nome,
    fotos: [for (final f in fotos) f.toEntity()],
  );

  factory MaquinaModel.fromEntity(Maquina e) => MaquinaModel(
    id: e.id,
    usuarioId: e.usuarioId,
    grupoId: e.grupo.id,
    nome: e.nome,
    fotos: [for (final f in e.fotos) FotoModel.fromEntity(f)],
  );
}

class TreinoModel {
  final int id;
  final int planoTreinoId;
  final String letra;
  final int posicaoFila;
  final List<int> grupoIds;

  const TreinoModel({
    required this.id,
    required this.planoTreinoId,
    required this.letra,
    required this.posicaoFila,
    required this.grupoIds,
  });

  factory TreinoModel.fromMap(
    Map<String, Object?> t, {
    required List<int> grupoIds,
  }) => TreinoModel(
    id: t['id'] as int,
    planoTreinoId: t['plano_treino_id'] as int,
    letra: t['letra'] as String,
    posicaoFila: t['posicao_fila'] as int,
    grupoIds: grupoIds,
  );

  Treino toEntity(Map<int, GrupoMuscular> grupos) => Treino(
    id: id,
    planoTreinoId: planoTreinoId,
    letra: letra,
    posicaoFila: posicaoFila,
    grupos: [for (final g in grupoIds) grupos[g]!],
  );
}

class PlanoTreinoModel {
  final int id;
  final int usuarioId;
  final String modelo;
  final bool ativo;
  final String criadoEm;
  final List<TreinoModel> treinos;

  const PlanoTreinoModel({
    required this.id,
    required this.usuarioId,
    required this.modelo,
    required this.ativo,
    required this.criadoEm,
    required this.treinos,
  });

  factory PlanoTreinoModel.fromMap(
    Map<String, Object?> p, {
    required List<TreinoModel> treinos,
  }) => PlanoTreinoModel(
    id: p['id'] as int,
    usuarioId: p['usuario_id'] as int,
    modelo: p['modelo'] as String,
    ativo: p['ativo'] == 1,
    criadoEm: p['criado_em'] as String,
    treinos: treinos,
  );

  PlanoTreino toEntity(Map<int, GrupoMuscular> grupos) => PlanoTreino(
    id: id,
    usuarioId: usuarioId,
    modelo: modelo,
    ativo: ativo,
    criadoEm: DateTime.parse(criadoEm),
    treinos: [for (final t in treinos) t.toEntity(grupos)],
  );
}

class ExercicioModel {
  final int? id;
  final int usuarioId;
  final int? treinoId;
  final int? maquinaId;
  final String nome;
  final String repeticao;
  final String? demonstracaoUrl;
  final int ordem;

  const ExercicioModel({
    this.id,
    required this.usuarioId,
    this.treinoId,
    this.maquinaId,
    required this.nome,
    required this.repeticao,
    this.demonstracaoUrl,
    required this.ordem,
  });

  factory ExercicioModel.fromMap(Map<String, Object?> l) => ExercicioModel(
    id: l['id'] as int,
    usuarioId: l['usuario_id'] as int,
    treinoId: l['treino_id'] as int?,
    maquinaId: l['maquina_id'] as int?,
    nome: l['nome'] as String,
    repeticao: l['repeticao'] as String,
    demonstracaoUrl: l['demonstracao_url'] as String?,
    ordem: l['ordem'] as int,
  );

  Map<String, Object?> toMap() => {
    'usuario_id': usuarioId,
    'treino_id': treinoId,
    'maquina_id': maquinaId,
    'nome': nome,
    'repeticao': repeticao,
    'ordem': ordem,
  };

  Exercicio toEntity() => Exercicio(
    id: id,
    usuarioId: usuarioId,
    treinoId: treinoId,
    maquinaId: maquinaId,
    nome: nome,
    repeticao: repeticao,
    demonstracaoUrl: demonstracaoUrl,
    ordem: ordem,
  );

  factory ExercicioModel.fromEntity(Exercicio e) => ExercicioModel(
    id: e.id,
    usuarioId: e.usuarioId,
    treinoId: e.treinoId,
    maquinaId: e.maquinaId,
    nome: e.nome,
    repeticao: e.repeticao,
    demonstracaoUrl: e.demonstracaoUrl,
    ordem: e.ordem,
  );
}

class ExercicioConcluidoModel {
  final int diaId;
  final int exercicioId;
  final String concluidoEm;

  const ExercicioConcluidoModel({
    required this.diaId,
    required this.exercicioId,
    required this.concluidoEm,
  });

  factory ExercicioConcluidoModel.fromMap(Map<String, Object?> l) =>
      ExercicioConcluidoModel(
        diaId: l['dia_id'] as int,
        exercicioId: l['exercicio_id'] as int,
        concluidoEm: l['concluido_em'] as String,
      );

  ExercicioConcluido toEntity() => ExercicioConcluido(
    diaId: diaId,
    exercicioId: exercicioId,
    concluidoEm: DateTime.parse(concluidoEm),
  );
}
