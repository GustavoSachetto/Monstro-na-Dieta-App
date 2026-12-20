import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

/// Celular e desktop: o áudio passa por um arquivo temporário.
Future<String> caminhoDeGravacao() async =>
    '${Directory.systemTemp.path}/gravacao_${DateTime.now().microsecondsSinceEpoch}.m4a';

Future<Uint8List> lerGravacao(String caminho) async {
  final arquivo = File(caminho);
  final bytes = await arquivo.readAsBytes();
  await arquivo.delete();
  return bytes;
}

Future<Source> fonteDoAudio(Uint8List bytes, String mime, int id) async {
  final arquivo = File('${Directory.systemTemp.path}/audio_$id');
  await arquivo.writeAsBytes(bytes);
  return DeviceFileSource(arquivo.path, mimeType: mime);
}
