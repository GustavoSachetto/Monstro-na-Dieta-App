import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:record/record.dart';

import '../../../domain/entity/audio.dart';
import 'audio_local_datasource.dart';
import 'arquivo_audio_io.dart'
    if (dart.library.js_interop) 'arquivo_audio_web.dart';

@LazySingleton(as: GravadorLocalDataSource, env: [Environment.prod])
class GravadorLocalDataSourceImpl implements GravadorLocalDataSource {
  AudioRecorder? _interno;
  AudioRecorder get _gravador => _interno ??= AudioRecorder();
  var _mime = 'audio/mp4';

  @override
  Future<bool> iniciar() async {
    if (!await _gravador.hasPermission()) return false;
    final opus =
        kIsWeb && await _gravador.isEncoderSupported(AudioEncoder.opus);
    _mime = opus ? 'audio/webm' : 'audio/mp4';
    await _gravador.start(
      RecordConfig(
        encoder: opus ? AudioEncoder.opus : AudioEncoder.aacLc,
        bitRate: 32000,
        sampleRate: opus ? 48000 : 22050,
        numChannels: 1,
      ),
      path: await caminhoDeGravacao(),
    );
    return true;
  }

  @override
  Future<void> pausar() => _gravador.pause();

  @override
  Future<void> retomar() => _gravador.resume();

  @override
  Future<AudioGravado?> parar() async {
    final caminho = await _gravador.stop();
    if (caminho == null) return null;
    return AudioGravado(bytes: await lerGravacao(caminho), mime: _mime);
  }

  @override
  Future<void> descartar() => _gravador.cancel();
}

@LazySingleton(as: TocadorLocalDataSource, env: [Environment.prod])
class TocadorLocalDataSourceImpl implements TocadorLocalDataSource {
  AudioPlayer? _interno;
  AudioPlayer get _player => _interno ??= AudioPlayer();

  @override
  Future<void> tocar(AudioGravado audio, int id) async =>
      _player.play(await fonteDoAudio(audio.bytes, audio.mime, id));

  @override
  Future<void> pausar() => _player.pause();

  @override
  Future<void> retomar() => _player.resume();

  @override
  Future<void> parar() async => _interno?.stop();

  @override
  Future<void> ir(Duration posicao) => _player.seek(posicao);

  @override
  Stream<Duration> get posicao => _player.onPositionChanged;

  @override
  Stream<void> get fim => _player.onPlayerComplete;
}
