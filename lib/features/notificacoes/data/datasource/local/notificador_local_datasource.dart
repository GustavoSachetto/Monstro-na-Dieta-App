import '../../../domain/entity/lembrete.dart';

abstract class NotificadorLocalDataSource {
  Future<void> agendar(List<Lembrete> lembretes, CanalNotificacao canal);

  Future<void> cancelar();
}
