import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/assistente_repository.dart';
import '../domain/audio.dart';

/// Toca um áudio da conversa por vez.
class ReproducaoController extends ChangeNotifier {
  ReproducaoController(this._repo, this._tocador);

  final AssistenteRepository _repo;
  final Tocador _tocador;
  final _escutas = <StreamSubscription<Object?>>[];

  /// Mensagem carregada no tocador.
  int? id;
  bool tocando = false;
  Duration posicao = Duration.zero;

  void _ouvir() {
    if (_escutas.isNotEmpty) return;
    _escutas.addAll([
      _tocador.posicao.listen((p) {
        posicao = p;
        notifyListeners();
      }),
      _tocador.fim.listen((_) => _limpar()),
    ]);
  }

  /// Toca, pausa ou continua. Falso se o áudio não puder ser tocado.
  Future<bool> alternar(int mensagemId) async {
    try {
      if (id == mensagemId) {
        tocando = !tocando;
        notifyListeners();
        await (tocando ? _tocador.retomar() : _tocador.pausar());
        return true;
      }
      await parar();
      final audio = await _repo.audio(mensagemId);
      if (audio == null) return false;
      _ouvir();
      id = mensagemId;
      tocando = true;
      notifyListeners();
      await _tocador.tocar(audio, mensagemId);
      return true;
    } catch (erro) {
      debugPrint('Falha ao tocar: $erro');
      _limpar();
      return false;
    }
  }

  Future<void> ir(Duration para) async {
    posicao = para;
    notifyListeners();
    await _tocador.ir(para);
  }

  Future<void> parar() async {
    if (id == null) return;
    _limpar();
    await _tocador.parar();
  }

  void _limpar() {
    id = null;
    tocando = false;
    posicao = Duration.zero;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final e in _escutas) {
      e.cancel();
    }
    super.dispose();
  }
}
