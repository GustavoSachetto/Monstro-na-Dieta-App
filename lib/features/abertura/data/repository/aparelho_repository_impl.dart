import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/condicoes_aparelho.dart';
import '../../domain/repository/aparelho_repository.dart';
import '../datasource/local/aparelho_local_datasource.dart';
import '../datasource/remote/conexao_remote_datasource.dart';

const _categoria = 'aparelho';

@LazySingleton(as: AparelhoRepository, env: [Environment.prod])
class AparelhoRepositoryImpl implements AparelhoRepository {
  final AparelhoLocalDataSource _local;
  final ConexaoRemoteDataSource _remote;

  AparelhoRepositoryImpl(this._local, this._remote);

  @override
  Stream<void> get mudancasDeRede => _local.mudancasDeRede;

  @override
  Future<Result<bool>> temInternet() =>
      ErrorMapper.guard(_categoria, _remote.responde);

  @override
  Future<Result<CondicoesAparelho>> verificar() =>
      ErrorMapper.guard(_categoria, () async {
        final (ram, livre) = await _local.memoria();
        return CondicoesAparelho(
          ramMb: ram,
          livreMb: livre,
          temInternet: await _remote.responde(),
        );
      });
}
