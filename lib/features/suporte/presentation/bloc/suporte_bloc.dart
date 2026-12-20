import '../../../../core/log/log_result.dart';
import '../../../../core/log/app_logger.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/mensagem_suporte.dart';
import '../../domain/usecase/adicionar_mensagem_suporte_usecase.dart';
import '../../domain/usecase/listar_mensagens_suporte_usecase.dart';

class SuporteState {
  final List<MensagemSuporte> mensagens;
  final Failure? falha;

  const SuporteState({this.mensagens = const [], this.falha});
}

@injectable
class SuporteBloc extends Cubit<SuporteState> {
  final AppLogger _log;
  final ListarMensagensSuporteUseCase _listar;
  final AdicionarMensagemSuporteUseCase _adicionar;
  var _enviando = false;

  SuporteBloc(this._log, this._listar, this._adicionar)
    : super(const SuporteState());

  Future<void> carregar() async {
    switch (await _listar().registrar(
      _log,
      'suporte',
      'listar',
      soFalhas: true,
    )) {
      case Success(:final data):
        emit(SuporteState(mensagens: data));
      case Error(:final failure):
        emit(SuporteState(mensagens: state.mensagens, falha: failure));
    }
  }

  Future<void> enviar(String texto, String resposta) async {
    if (_enviando) return;
    _enviando = true;
    for (final (doUsuario, fala) in [(true, texto), (false, resposta)]) {
      await _adicionar(
        MensagemSuporte(
          doUsuario: doUsuario,
          texto: fala,
          criadoEm: DateTime.now(),
        ),
      ).registrar(_log, 'suporte', 'enviar_mensagem');
    }
    _enviando = false;
    await carregar();
  }
}
