import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/auth_repository.dart';

@injectable
class SairUseCase {
  final AuthRepository _repository;

  const SairUseCase(this._repository);

  Future<Result<void>> call() => _repository.sair();
}
