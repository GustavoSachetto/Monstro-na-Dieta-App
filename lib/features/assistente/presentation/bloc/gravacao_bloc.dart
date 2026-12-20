import '../../../../core/log/app_logger.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entity/audio.dart';
import '../../domain/usecase/gravar_audio_usecase.dart';

enum EstadoGravacao { ocioso, segurando, travada }

enum Aviso { nenhum, curto, semPermissao, falha }

class GravacaoState {
  final EstadoGravacao estado;
  final bool pausada;
  final int decimos;

  const GravacaoState({
    this.estado = EstadoGravacao.ocioso,
    this.pausada = false,
    this.decimos = 0,
  });
}

@injectable
class GravacaoBloc extends Cubit<GravacaoState> {
  final AppLogger _log;
  GravacaoBloc(this._log, this._gravador) : super(const GravacaoState());

  final GravarAudioUseCase _gravador;

  Future<void> Function(AudioGravado audio, int segundos)? aoEnviar;

  static const _passo = Duration(milliseconds: 100);

  EstadoGravacao get estado => state.estado;

  bool get pausada => state.pausada;

  Timer? _relogio;
  var _decimos = 0;
  var _gravando = false;
  var _iniciando = false;
  var _sessao = 0;

  int get segundos => _decimos ~/ 10;

  bool get noLimite => _decimos >= limiteDeAudio.inSeconds * 10;

  bool get temAudio => _gravando && _decimos >= 10;

  void _publicar({EstadoGravacao? estado, bool? pausada}) => emit(
    GravacaoState(
      estado: estado ?? state.estado,
      pausada: pausada ?? state.pausada,
      decimos: _decimos,
    ),
  );

  Future<Aviso> iniciar() async {
    if (state.estado != EstadoGravacao.ocioso || _iniciando) {
      return Aviso.nenhum;
    }
    final sessao = ++_sessao;
    _decimos = 0;
    _publicar(estado: EstadoGravacao.segurando, pausada: false);
    _iniciando = true;
    var permitido = false;
    var falhou = false;
    try {
      permitido = await _gravador.iniciar();
    } catch (erro) {
      debugPrint('Falha ao gravar: $erro');
      _log.erro('audio', 'falha_ao_gravar', erro: erro);
      falhou = true;
    }
    _iniciando = false;
    if (sessao != _sessao) {
      if (permitido) await _gravador.descartar();
      return Aviso.nenhum;
    }
    if (!permitido) {
      _zerar();
      return falhou ? Aviso.falha : Aviso.semPermissao;
    }
    _gravando = true;
    _contar();
    return Aviso.nenhum;
  }

  void _contar() {
    _relogio?.cancel();
    _relogio = Timer.periodic(_passo, (_) {
      _decimos++;
      if (noLimite) {
        _publicar(estado: EstadoGravacao.travada);
        pausar();
      } else if (_decimos % 10 == 0) {
        _publicar();
      }
    });
  }

  void travar() {
    if (state.estado != EstadoGravacao.segurando) return;
    _publicar(estado: EstadoGravacao.travada);
  }

  Future<Aviso> soltar() async {
    if (state.estado != EstadoGravacao.segurando) return Aviso.nenhum;
    if (!temAudio) {
      await descartar();
      return Aviso.curto;
    }
    await enviar();
    return Aviso.nenhum;
  }

  Future<void> pausar() async {
    if (!_gravando || state.pausada) return;
    _relogio?.cancel();
    _publicar(pausada: true);
    await _gravador.pausar();
  }

  Future<void> retomar() async {
    if (!_gravando || !state.pausada || noLimite) return;
    _contar();
    _publicar(pausada: false);
    await _gravador.retomar();
  }

  Future<void> enviar() async {
    if (!_gravando) return;
    final duracao = segundos < 1 ? 1 : segundos;
    _sessao++;
    _zerar();
    final audio = await _gravador.parar();
    if (audio != null) await aoEnviar?.call(audio, duracao);
  }

  Future<void> descartar() async {
    if (state.estado == EstadoGravacao.ocioso) return;
    final estavaGravando = _gravando;
    _sessao++;
    _zerar();
    if (estavaGravando) await _gravador.descartar();
  }

  void _zerar() {
    _relogio?.cancel();
    _gravando = false;
    if (!isClosed) {
      emit(
        GravacaoState(
          estado: EstadoGravacao.ocioso,
          pausada: false,
          decimos: _decimos,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _relogio?.cancel();
    _sessao++;
    if (_gravando) _gravador.descartar();
    return super.close();
  }
}
