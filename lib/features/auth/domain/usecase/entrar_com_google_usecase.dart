import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/sessao.dart';
import '../repository/auth_repository.dart';

@injectable
class EntrarComGoogleUseCase {
  final AuthRepository _repository;

  const EntrarComGoogleUseCase(this._repository);

  Future<Result<Sessao>> call() => _repository.entrarComGoogle();
}
