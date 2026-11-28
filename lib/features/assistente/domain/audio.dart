import 'dart:typed_data';

const limiteDeAudio = Duration(minutes: 10);

class AudioGravado {
  const AudioGravado({required this.bytes, required this.mime});

  final Uint8List bytes;
  final String mime;
}

abstract interface class Gravador {
  /// Falso quando não há permissão para usar o microfone.
  Future<bool> iniciar();
  Future<void> pausar();
  Future<void> retomar();

  /// Encerra e devolve o que foi gravado.
  Future<AudioGravado?> parar();
  Future<void> descartar();
}

abstract interface class Tocador {
  Future<void> tocar(AudioGravado audio, int id);
  Future<void> pausar();
  Future<void> retomar();
  Future<void> parar();
  Future<void> ir(Duration posicao);
  Stream<Duration> get posicao;
  Stream<void> get fim;
}
