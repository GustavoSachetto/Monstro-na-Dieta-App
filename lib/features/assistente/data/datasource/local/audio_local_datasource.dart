import '../../../domain/entity/audio.dart';

abstract class GravadorLocalDataSource {
  Future<bool> iniciar();

  Future<void> pausar();

  Future<void> retomar();

  Future<AudioGravado?> parar();

  Future<void> descartar();
}

abstract class TocadorLocalDataSource {
  Future<void> tocar(AudioGravado audio, int id);

  Future<void> pausar();

  Future<void> retomar();

  Future<void> parar();

  Future<void> ir(Duration posicao);

  Stream<Duration> get posicao;

  Stream<void> get fim;
}
