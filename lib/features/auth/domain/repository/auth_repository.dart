import '../../../../core/utils/result.dart';
import '../entity/sessao.dart';

abstract interface class AuthRepository {
  Future<Result<Sessao?>> sessaoAtual();

  Future<Result<Sessao>> entrarComSenha(String email, String senha);

  Future<Result<Sessao>> entrarComGoogle();

  Future<Result<void>> sair();
}
