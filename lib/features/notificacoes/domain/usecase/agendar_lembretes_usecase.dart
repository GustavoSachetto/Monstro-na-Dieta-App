import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/lembrete.dart';
import '../repository/notificador_repository.dart';

@injectable
class AgendarLembretesUseCase {
  final NotificadorRepository _repository;

  const AgendarLembretesUseCase(this._repository);

  Future<Result<void>> call(List<Lembrete> lembretes, CanalNotificacao canal) =>
      _repository.agendar(lembretes, canal);
}
