import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/usuario.dart';
import '../repository/dieta_repository.dart';

@injectable
class SalvarUsuarioUseCase {
  final DietaRepository _repository;

  const SalvarUsuarioUseCase(this._repository);

  Future<Result<void>> call(Usuario usuario) =>
      _repository.salvarUsuario(usuario);
}
