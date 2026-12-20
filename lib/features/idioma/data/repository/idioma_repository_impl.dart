import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/repository/idioma_repository.dart';
import '../datasource/local/idioma_local_datasource.dart';

const _categoria = 'idioma';

@LazySingleton(as: IdiomaRepository)
class IdiomaRepositoryImpl implements IdiomaRepository {
  final IdiomaLocalDataSource _local;

  IdiomaRepositoryImpl(this._local);

  @override
  Future<Result<String?>> obterCodigo() =>
      ErrorMapper.guard(_categoria, _local.obterCodigo);

  @override
  Future<Result<void>> salvarCodigo(String codigo) =>
      ErrorMapper.guard(_categoria, () => _local.salvarCodigo(codigo));
}
