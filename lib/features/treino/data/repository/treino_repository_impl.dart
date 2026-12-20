import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/exercicio.dart';
import '../../domain/entity/exercicio_do_modelo.dart';
import '../../domain/entity/grupo_muscular.dart';
import '../../domain/entity/maquina.dart';
import '../../domain/entity/plano_treino.dart';
import '../../domain/repository/treino_repository.dart';
import '../datasource/local/treino_local_datasource.dart';
import '../model/treino_models.dart';

const _categoria = 'treino';

@LazySingleton(as: TreinoRepository)
class TreinoRepositoryImpl implements TreinoRepository {
  final TreinoLocalDataSource _local;

  TreinoRepositoryImpl(this._local);

  Future<Map<int, GrupoMuscular>> _gruposPorId() async => {
    for (final g in await _local.grupos()) g.id: g.toEntity(),
  };

  @override
  Future<Result<List<GrupoMuscular>>> grupos() => ErrorMapper.guard(
    _categoria,
    () async => [for (final g in await _local.grupos()) g.toEntity()],
  );

  @override
  Future<Result<List<Maquina>>> maquinas() => ErrorMapper.guard(
    _categoria,
    () async {
      final porId = await _gruposPorId();
      return [
        for (final m in await _local.maquinas()) m.toEntity(porId[m.grupoId]!),
      ];
    },
  );

  @override
  Future<Result<void>> salvarMaquina(Maquina maquina) => ErrorMapper.guard(
    _categoria,
    () => _local.salvarMaquina(MaquinaModel.fromEntity(maquina)),
  );

  @override
  Future<Result<void>> excluirMaquina(int id) =>
      ErrorMapper.guard(_categoria, () => _local.excluirMaquina(id));

  @override
  Future<Result<PlanoTreino?>> plano({required bool ativo}) =>
      ErrorMapper.guard(_categoria, () async {
        final modelo = await _local.plano(ativo: ativo);
        return modelo?.toEntity(await _gruposPorId());
      });

  @override
  Future<Result<void>> salvarModelo(Map<String, List<String>> modelo) =>
      ErrorMapper.guard(_categoria, () => _local.salvarModelo(modelo));

  @override
  Future<Result<void>> separar(
    Map<String, List<String>> modelo,
    List<ExercicioDoModelo> exercicios,
  ) => ErrorMapper.guard(_categoria, () => _local.separar(modelo, exercicios));

  @override
  Future<Result<void>> reordenarFila(List<String> letras) =>
      ErrorMapper.guard(_categoria, () => _local.reordenarFila(letras));

  @override
  Future<Result<List<Exercicio>>> exercicios() => ErrorMapper.guard(
    _categoria,
    () async => [for (final e in await _local.exercicios()) e.toEntity()],
  );

  @override
  Future<Result<void>> salvarExercicio(Exercicio exercicio) =>
      ErrorMapper.guard(
        _categoria,
        () => _local.salvarExercicio(ExercicioModel.fromEntity(exercicio)),
      );

  @override
  Future<Result<void>> excluirExercicio(int id) =>
      ErrorMapper.guard(_categoria, () => _local.excluirExercicio(id));

  @override
  Future<Result<List<ExercicioConcluido>>> concluidos(String data) =>
      ErrorMapper.guard(
        _categoria,
        () async => [
          for (final c in await _local.concluidos(data)) c.toEntity(),
        ],
      );

  @override
  Future<Result<void>> marcar(
    String data,
    int exercicioId, {
    required bool concluido,
  }) => ErrorMapper.guard(
    _categoria,
    () => _local.marcar(data, exercicioId, concluido: concluido),
  );

  @override
  Future<Result<Set<String>>> diasComTreino() =>
      ErrorMapper.guard(_categoria, _local.diasComTreino);
}
