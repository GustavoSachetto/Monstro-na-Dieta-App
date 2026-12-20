import '../../../../core/utils/result.dart';
import '../entity/lembrete.dart';

abstract interface class NotificadorRepository {
  Future<Result<void>> agendar(
    List<Lembrete> lembretes,
    CanalNotificacao canal,
  );

  Future<Result<void>> cancelar();
}
