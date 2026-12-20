import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/usuario.dart';
import '../repository/dieta_repository.dart';

@injectable
class ObterUsuarioUseCase {
  final DietaRepository _repository;

  const ObterUsuarioUseCase(this._repository);

  Future<Result<Usuario>> call() => _repository.obterUsuario();
}
