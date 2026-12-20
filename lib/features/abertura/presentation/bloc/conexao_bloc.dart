import '../../../../core/error/exceptions.dart';
import '../../../../core/log/app_logger.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../../domain/entity/condicoes_aparelho.dart';
import '../../domain/usecase/observar_mudancas_de_rede_usecase.dart';
import '../../domain/usecase/verificar_aparelho_usecase.dart';
import '../../domain/usecase/verificar_internet_usecase.dart';

class ConexaoState {
  final bool semInternet;

  const ConexaoState({this.semInternet = false});
}

@lazySingleton
class ConexaoBloc extends Cubit<ConexaoState> {
  final AppLogger _log;
  final VerificarAparelhoUseCase _verificarAparelho;
  final VerificarInternetUseCase _verificarInternet;
  final ObservarMudancasDeRedeUseCase _mudancas;

  ConexaoBloc(
    this._log,
    this._verificarAparelho,
    this._verificarInternet,
    this._mudancas,
  ) : super(const ConexaoState());

  bool consultarSempre = true;

  static const _semRede = Duration(seconds: 10);
  static const _comRede = Duration(seconds: 30);

  VoidCallback? aoReconectar;
  VoidCallback? aoDesconectar;

  Timer? _consulta;
  StreamSubscription<void>? _aviso;
  var _verificando = false;

  bool get semInternet => state.semInternet;

  Future<CondicoesAparelho> verificarAparelho() async =>
      (await _verificarAparelho()).dataOrNull ??
      const CondicoesAparelho(temInternet: true);

  void iniciar() {
    if (_aviso != null) return;
    _aviso = _mudancas().listen((_) => verificar());
    _agendar();
  }

  void entrarOffline() {
    emit(const ConexaoState(semInternet: true));
    iniciar();
    _agendar();
  }

  void _agendar() {
    _consulta?.cancel();
    if (!semInternet && !consultarSempre) return;
    _consulta = Timer.periodic(
      semInternet ? _semRede : _comRede,
      (_) => verificar(),
    );
  }

  Future<bool> _temInternet() async =>
      (await _verificarInternet()).dataOrNull ?? false;

  Future<void> verificar() async {
    if (_verificando) return;
    _verificando = true;
    try {
      var tem = await _temInternet();
      if (!tem && !semInternet) {
        await Future<void>.delayed(const Duration(seconds: 2));
        tem = await _temInternet();
      }
      if (tem != semInternet) return;
      emit(ConexaoState(semInternet: !tem));
      if (tem) {
        await _log.sucesso('rede', 'conexao_restabelecida');
      } else {
        await _log.erro(
          'rede',
          'conexao_perdida',
          erro: const NetworkException(),
        );
      }
      _agendar();
      (tem ? aoReconectar : aoDesconectar)?.call();
    } finally {
      _verificando = false;
    }
  }

  @override
  Future<void> close() {
    _consulta?.cancel();
    _aviso?.cancel();
    return super.close();
  }
}
