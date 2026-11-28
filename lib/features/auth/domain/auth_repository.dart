import 'sessao.dart';

abstract interface class AuthRepository {
  Future<Sessao?> sessaoAtual();
  Future<Sessao> entrarComSenha(String email, String senha);
  Future<Sessao> entrarComGoogle();
  Future<void> atualizarEmail(String email);
  Future<void> sair();
}
