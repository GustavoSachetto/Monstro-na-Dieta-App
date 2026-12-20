import '../entity/audio.dart';

abstract interface class GravadorRepository {
  Future<bool> iniciar();

  Future<void> pausar();

  Future<void> retomar();

  Future<AudioGravado?> parar();

  Future<void> descartar();
}
