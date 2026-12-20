import '../entity/audio.dart';

abstract interface class TocadorRepository {
  Future<void> tocar(AudioGravado audio, int id);

  Future<void> pausar();

  Future<void> retomar();

  Future<void> parar();

  Future<void> ir(Duration posicao);

  Stream<Duration> get posicao;

  Stream<void> get fim;
}
