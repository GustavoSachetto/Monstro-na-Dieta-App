import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/alimento.dart';
import '../../domain/repository/alimento_repository.dart';
import '../datasource/local/alimento_local_datasource.dart';
import '../model/alimento_model.dart';

const _categoria = 'alimentos';

@LazySingleton(as: AlimentoRepository)
class AlimentoRepositoryImpl implements AlimentoRepository {
  final AlimentoLocalDataSource _local;

  AlimentoRepositoryImpl(this._local);

  @override
  Future<Result<List<Alimento>>> listar() => ErrorMapper.guard(
    _categoria,
    () async => [for (final m in await _local.listar()) m.toEntity()],
  );

  @override
  Future<Result<int>> salvar(Alimento alimento) => ErrorMapper.guard(
    _categoria,
    () => _local.salvar(AlimentoModel.fromEntity(alimento)),
  );

  @override
  Future<Result<void>> excluir(int id) =>
      ErrorMapper.guard(_categoria, () => _local.excluir(id));
}
