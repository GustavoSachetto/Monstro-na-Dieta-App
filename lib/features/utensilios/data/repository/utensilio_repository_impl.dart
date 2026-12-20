import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/utensilio.dart';
import '../../domain/repository/utensilio_repository.dart';
import '../datasource/local/utensilio_local_datasource.dart';
import '../model/utensilio_model.dart';

const _categoria = 'utensilios';

@LazySingleton(as: UtensilioRepository)
class UtensilioRepositoryImpl implements UtensilioRepository {
  final UtensilioLocalDataSource _local;

  UtensilioRepositoryImpl(this._local);

  @override
  Future<Result<List<Utensilio>>> listar() => ErrorMapper.guard(
    _categoria,
    () async => [for (final m in await _local.listar()) m.toEntity()],
  );

  @override
  Future<Result<int>> salvar(Utensilio utensilio) => ErrorMapper.guard(
    _categoria,
    () => _local.salvar(UtensilioModel.fromEntity(utensilio)),
  );

  @override
  Future<Result<void>> excluir(int id) =>
      ErrorMapper.guard(_categoria, () => _local.excluir(id));
}
