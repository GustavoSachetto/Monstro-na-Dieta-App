import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/audio.dart';

enum EstadoGravacao { ocioso, segurando, travada }

/// O que aconteceu ao começar ou soltar o microfone.
enum Aviso { nenhum, curto, semPermissao, falha }

/// Segurar grava, soltar envia; travada, dá para pausar e continuar.
class GravacaoController extends ChangeNotifier {
  GravacaoController(this._gravador, {required this.aoEnviar});

  final Gravador _gravador;
  final Future<void> Function(AudioGravado audio, int segundos) aoEnviar;

  static const _passo = Duration(milliseconds: 100);

  EstadoGravacao estado = EstadoGravacao.ocioso;
  bool pausada = false;
  var _decimos = 0;
  Timer? _relogio;

  /// O microfone já está de fato gravando.
  var _gravando = false;
  var _iniciando = false;
  var _sessao = 0;

  int get segundos => _decimos ~/ 10;
  bool get noLimite => _decimos >= limiteDeAudio.inSeconds * 10;

  /// Já há o bastante para valer a pena guardar.
  bool get temAudio => _gravando && _decimos >= 10;

  Future<Aviso> iniciar() async {
    if (estado != EstadoGravacao.ocioso || _iniciando) return Aviso.nenhum;
    final sessao = ++_sessao;
    estado = EstadoGravacao.segurando;
    pausada = false;
    _decimos = 0;
    notifyListeners();
    _iniciando = true;
    var permitido = false;
    var falhou = false;
    try {
      permitido = await _gravador.iniciar();
    } catch (erro) {
      debugPrint('Falha ao gravar: $erro');
      falhou = true;
    }
    _iniciando = false;
    // soltou o botão antes de o microfone abrir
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
        // fica guardado para enviar ou descartar
        estado = EstadoGravacao.travada;
        pausar();
      } else if (_decimos % 10 == 0) {
        notifyListeners();
      }
    });
  }

  void travar() {
    if (estado != EstadoGravacao.segurando) return;
    estado = EstadoGravacao.travada;
    notifyListeners();
  }

  /// Soltou o dedo sem travar.
  Future<Aviso> soltar() async {
    if (estado != EstadoGravacao.segurando) return Aviso.nenhum;
    if (!temAudio) {
      await descartar();
      return Aviso.curto;
    }
    await enviar();
    return Aviso.nenhum;
  }

  Future<void> pausar() async {
    if (!_gravando || pausada) return;
    pausada = true;
    _relogio?.cancel();
    notifyListeners();
    await _gravador.pausar();
  }

  Future<void> retomar() async {
    if (!_gravando || !pausada || noLimite) return;
    pausada = false;
    _contar();
    notifyListeners();
    await _gravador.retomar();
  }

  Future<void> enviar() async {
    if (!_gravando) return;
    final duracao = segundos < 1 ? 1 : segundos;
    _sessao++;
    _zerar();
    final audio = await _gravador.parar();
    if (audio != null) await aoEnviar(audio, duracao);
  }

  Future<void> descartar() async {
    if (estado == EstadoGravacao.ocioso) return;
    final estavaGravando = _gravando;
    _sessao++;
    _zerar();
    // se o microfone ainda está abrindo, quem o abriu descarta
    if (estavaGravando) await _gravador.descartar();
  }

  void _zerar() {
    _relogio?.cancel();
    _gravando = false;
    pausada = false;
    estado = EstadoGravacao.ocioso;
    notifyListeners();
  }

  @override
  void dispose() {
    _relogio?.cancel();
    _sessao++;
    if (_gravando) _gravador.descartar();
    super.dispose();
  }
}
