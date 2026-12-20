import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../../dia/domain/entity/dia.dart';
import '../../domain/entity/refeicao.dart';
import '../../domain/entity/registro_refeicao.dart';
import '../../domain/repository/refeicao_repository.dart';
import '../datasource/local/refeicao_local_datasource.dart';
import '../model/refeicao_model.dart';
import '../model/registro_refeicao_model.dart';

const _categoria = 'refeicoes';

@LazySingleton(as: RefeicaoRepository)
class RefeicaoRepositoryImpl implements RefeicaoRepository {
  final RefeicaoLocalDataSource _local;

  RefeicaoRepositoryImpl(this._local);

  List<RefeicaoModel> _models(List<Refeicao> lista) => [
    for (final r in lista) RefeicaoModel.fromEntity(r),
  ];

  @override
  Future<Result<List<Refeicao>>> listar() => ErrorMapper.guard(
    _categoria,
    () async => [for (final m in await _local.listar()) m.toEntity()],
  );

  @override
  Future<Result<void>> adicionar(
    Refeicao nova,
    List<Refeicao> redistribuidas,
  ) => ErrorMapper.guard(
    _categoria,
    () => _local.adicionar(
      RefeicaoModel.fromEntity(nova),
      _models(redistribuidas),
    ),
  );

  @override
  Future<Result<void>> excluir(int id, List<Refeicao> redistribuidas) =>
      ErrorMapper.guard(
        _categoria,
        () => _local.excluir(id, _models(redistribuidas)),
      );

  @override
  Future<Result<void>> reordenar(List<int> ids) =>
      ErrorMapper.guard(_categoria, () => _local.reordenar(ids));

  @override
  Future<Result<void>> adicionarAlimento(int refeicaoId, int alimentoId) =>
      ErrorMapper.guard(
        _categoria,
        () => _local.adicionarAlimento(refeicaoId, alimentoId),
      );

  @override
  Future<Result<void>> removerAlimento(int refeicaoId, int alimentoId) =>
      ErrorMapper.guard(
        _categoria,
        () => _local.removerAlimento(refeicaoId, alimentoId),
      );

  @override
  Future<Result<void>> definirQuantidade(
    int refeicaoId,
    int alimentoId,
    double? quantidade,
  ) => ErrorMapper.guard(
    _categoria,
    () => _local.definirQuantidade(refeicaoId, alimentoId, quantidade),
  );

  @override
  Future<Result<Dia?>> dia(String data) => ErrorMapper.guard(
    _categoria,
    () async => (await _local.dia(data))?.toEntity(),
  );

  @override
  Future<Result<void>> salvarKcalTreino(String data, int kcal) =>
      ErrorMapper.guard(_categoria, () => _local.salvarKcalTreino(data, kcal));

  @override
  Future<Result<List<RegistroRefeicao>>> registrosDoDia(String data) =>
      ErrorMapper.guard(
        _categoria,
        () async => [
          for (final m in await _local.registrosDoDia(data)) m.toEntity(),
        ],
      );

  @override
  Future<Result<void>> registrar(String data, RegistroRefeicao registro) =>
      ErrorMapper.guard(
        _categoria,
        () =>
            _local.registrar(data, RegistroRefeicaoModel.fromEntity(registro)),
      );

  @override
  Future<Result<void>> removerRegistro(int id) =>
      ErrorMapper.guard(_categoria, () => _local.removerRegistro(id));

  @override
  Future<Result<List<ResumoDia>>> resumoDosDias() => ErrorMapper.guard(
    _categoria,
    () async => [for (final m in await _local.resumoDosDias()) m.toEntity()],
  );
}
