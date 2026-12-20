import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/lembrete.dart';
import '../../domain/repository/notificador_repository.dart';
import '../datasource/local/notificador_local_datasource.dart';

const _categoria = 'notificacoes';

@LazySingleton(as: NotificadorRepository, env: [Environment.prod])
class NotificadorRepositoryImpl implements NotificadorRepository {
  final NotificadorLocalDataSource _local;

  NotificadorRepositoryImpl(this._local);

  @override
  Future<Result<void>> agendar(
    List<Lembrete> lembretes,
    CanalNotificacao canal,
  ) => ErrorMapper.guard(_categoria, () => _local.agendar(lembretes, canal));

  @override
  Future<Result<void>> cancelar() =>
      ErrorMapper.guard(_categoria, _local.cancelar);
}
