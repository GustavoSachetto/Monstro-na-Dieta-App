import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;

/// Web: o navegador grava em memória e devolve um endereço `blob:`.
Future<String> caminhoDeGravacao() async => 'gravacao';

Future<Uint8List> lerGravacao(String caminho) =>
    http.readBytes(Uri.parse(caminho));

Future<Source> fonteDoAudio(Uint8List bytes, String mime, int id) async =>
    BytesSource(bytes, mimeType: mime);
