import '../../../../core/log/log_result.dart';
import '../../../../core/log/app_logger.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/sessao.dart';
import '../../domain/usecase/entrar_com_google_usecase.dart';
import '../../domain/usecase/entrar_com_senha_usecase.dart';
import '../../domain/usecase/obter_sessao_usecase.dart';
import '../../domain/usecase/sair_usecase.dart';
import '../../domain/usecase/validar_email_usecase.dart';
import '../../domain/usecase/validar_senha_usecase.dart';
import 'rascunho_cadastro.dart';

class AuthState {
  final Sessao? sessao;
  final bool entrando;
  final Failure? falha;

  const AuthState({this.sessao, this.entrando = false, this.falha});

  bool get logado => sessao != null;
}

@lazySingleton
class AuthBloc extends Cubit<AuthState> {
  final AppLogger _log;
  final ObterSessaoUseCase _obterSessao;
  final EntrarComSenhaUseCase _entrarComSenha;
  final EntrarComGoogleUseCase _entrarComGoogle;
  final SairUseCase _sair;
  final ValidarEmailUseCase _validarEmail;
  final ValidarSenhaUseCase _validarSenha;

  AuthBloc(
    this._log,
    this._obterSessao,
    this._entrarComSenha,
    this._entrarComGoogle,
    this._sair,
    this._validarEmail,
    this._validarSenha,
  ) : super(const AuthState());

  final rascunho = RascunhoCadastro();

  Sessao? get sessao => state.sessao;

  bool get logado => state.logado;

  bool get entrando => state.entrando;

  Failure? validarEmail(String email) => _validarEmail(email).failureOrNull;

  Failure? validarSenha(String senha) => _validarSenha(senha).failureOrNull;

  Future<void> carregar() async {
    emit(
      AuthState(
        sessao: (await _obterSessao().registrar(
          _log,
          'autenticacao',
          'obter_sessao',
          soFalhas: true,
        )).dataOrNull,
      ),
    );
  }

  Future<void> _entrar(Future<Result<Sessao>> Function() acao) async {
    if (state.entrando) return;
    emit(AuthState(sessao: state.sessao, entrando: true));
    switch (await acao().registrar(_log, 'autenticacao', 'login')) {
      case Success(:final data):
        emit(AuthState(sessao: data));
      case Error(:final failure):
        emit(AuthState(sessao: state.sessao, falha: failure));
    }
  }

  Future<void> entrar(String email, String senha) =>
      _entrar(() => _entrarComSenha(email, senha));

  Future<void> entrarComGoogle() => _entrar(() => _entrarComGoogle());

  Future<void> sair() async {
    await _sair().registrar(_log, 'autenticacao', 'logout');
    rascunho.limpar();
    emit(const AuthState());
  }
}
