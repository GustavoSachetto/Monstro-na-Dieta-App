import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/sessao.dart';
import '../repository/auth_repository.dart';

@injectable
class ObterSessaoUseCase {
  final AuthRepository _repository;

  const ObterSessaoUseCase(this._repository);

  Future<Result<Sessao?>> call() => _repository.sessaoAtual();
}
