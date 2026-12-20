import 'package:injectable/injectable.dart';

import '../entity/audio.dart';
import '../repository/tocador_repository.dart';

@injectable
class TocarAudioUseCase {
  final TocadorRepository _tocador;

  const TocarAudioUseCase(this._tocador);

  Stream<Duration> get posicao => _tocador.posicao;

  Stream<void> get fim => _tocador.fim;

  Future<void> tocar(AudioGravado audio, int id) => _tocador.tocar(audio, id);

  Future<void> pausar() => _tocador.pausar();

  Future<void> retomar() => _tocador.retomar();

  Future<void> parar() => _tocador.parar();

  Future<void> ir(Duration posicao) => _tocador.ir(posicao);
}
