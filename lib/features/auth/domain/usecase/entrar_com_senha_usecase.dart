import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/sessao.dart';
import '../repository/auth_repository.dart';

@injectable
class EntrarComSenhaUseCase {
  final AuthRepository _repository;

  const EntrarComSenhaUseCase(this._repository);

  Future<Result<Sessao>> call(String email, String senha) =>
      _repository.entrarComSenha(email, senha);
}
