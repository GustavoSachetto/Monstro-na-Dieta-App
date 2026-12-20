import '../../../../core/log/app_logger.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../../domain/usecase/obter_audio_usecase.dart';
import '../../domain/usecase/tocar_audio_usecase.dart';

class ReproducaoState {
  final int? id;
  final bool tocando;
  final Duration posicao;

  const ReproducaoState({
    this.id,
    this.tocando = false,
    this.posicao = Duration.zero,
  });
}

@lazySingleton
class ReproducaoBloc extends Cubit<ReproducaoState> {
  final AppLogger _log;
  ReproducaoBloc(this._log, this._obterAudio, this._tocador)
    : super(const ReproducaoState());

  final ObterAudioUseCase _obterAudio;
  final TocarAudioUseCase _tocador;
  final _escutas = <StreamSubscription<Object?>>[];

  int? get id => state.id;

  bool get tocando => state.tocando;

  Duration get posicao => state.posicao;

  void _ouvir() {
    if (_escutas.isNotEmpty) return;
    _escutas.addAll([
      _tocador.posicao.listen(
        (p) => emit(
          ReproducaoState(id: state.id, tocando: state.tocando, posicao: p),
        ),
      ),
      _tocador.fim.listen((_) => _limpar()),
    ]);
  }

  Future<bool> alternar(int mensagemId) async {
    try {
      if (state.id == mensagemId) {
        final tocando = !state.tocando;
        emit(
          ReproducaoState(
            id: state.id,
            tocando: tocando,
            posicao: state.posicao,
          ),
        );
        await (tocando ? _tocador.retomar() : _tocador.pausar());
        return true;
      }
      await parar();
      final audio = (await _obterAudio(mensagemId)).dataOrNull;
      if (audio == null) return false;
      _ouvir();
      emit(ReproducaoState(id: mensagemId, tocando: true));
      await _tocador.tocar(audio, mensagemId);
      return true;
    } catch (erro) {
      debugPrint('Falha ao tocar: $erro');
      _log.erro('audio', 'falha_ao_tocar', erro: erro);
      _limpar();
      return false;
    }
  }

  Future<void> ir(Duration para) async {
    emit(ReproducaoState(id: state.id, tocando: state.tocando, posicao: para));
    await _tocador.ir(para);
  }

  Future<void> parar() async {
    if (state.id == null) return;
    _limpar();
    await _tocador.parar();
  }

  void _limpar() {
    if (!isClosed) emit(const ReproducaoState());
  }

  @override
  Future<void> close() {
    for (final e in _escutas) {
      e.cancel();
    }
    return super.close();
  }
}
