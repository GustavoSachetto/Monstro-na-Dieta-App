import 'dart:typed_data';

const limiteDeAudio = Duration(minutes: 10);

class AudioGravado {
  const AudioGravado({required this.bytes, required this.mime});

  final Uint8List bytes;
  final String mime;
}
