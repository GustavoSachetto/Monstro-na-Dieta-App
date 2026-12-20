import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/notificador_repository.dart';

@injectable
class CancelarLembretesUseCase {
  final NotificadorRepository _repository;

  const CancelarLembretesUseCase(this._repository);

  Future<Result<void>> call() => _repository.cancelar();
}
