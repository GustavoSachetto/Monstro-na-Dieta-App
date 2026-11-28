import 'package:flutter/foundation.dart';

import '../domain/auth_repository.dart';
import '../domain/sessao.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repo);

  final AuthRepository _repo;
  Sessao? sessao;
  bool entrando = false;

  bool get logado => sessao != null;

  Future<void> carregar() async {
    sessao = await _repo.sessaoAtual();
    notifyListeners();
  }

  Future<void> _entrar(Future<Sessao> Function() acao) async {
    if (entrando) return;
    entrando = true;
    notifyListeners();
    try {
      sessao = await acao();
    } finally {
      entrando = false;
      notifyListeners();
    }
  }

  Future<void> entrar(String email, String senha) =>
      _entrar(() => _repo.entrarComSenha(email, senha));

  Future<void> entrarComGoogle() => _entrar(_repo.entrarComGoogle);

  Future<void> atualizarEmail(String email) async {
    await _repo.atualizarEmail(email);
    await carregar();
  }

  Future<void> sair() async {
    await _repo.sair();
    sessao = null;
    notifyListeners();
  }
}
