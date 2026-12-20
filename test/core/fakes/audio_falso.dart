import 'dart:async';
import 'dart:typed_data';

import 'package:monstro_na_dieta/features/assistente/domain/entity/audio.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/gravador_repository.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/tocador_repository.dart';

class GravadorFalso implements GravadorRepository {
  GravadorFalso({this.permitido = true});

  bool permitido;
  final chamadas = <String>[];

  @override
  Future<bool> iniciar() async {
    chamadas.add('iniciar');
    return permitido;
  }

  @override
  Future<void> pausar() async => chamadas.add('pausar');

  @override
  Future<void> retomar() async => chamadas.add('retomar');

  @override
  Future<AudioGravado?> parar() async {
    chamadas.add('parar');
    return AudioGravado(
      bytes: Uint8List.fromList([1, 2, 3]),
      mime: 'audio/mp4',
    );
  }

  @override
  Future<void> descartar() async => chamadas.add('descartar');
}

class TocadorFalso implements TocadorRepository {
  final chamadas = <String>[];
  final fimDoAudio = StreamController<void>.broadcast(sync: true);

  @override
  Future<void> tocar(AudioGravado audio, int id) async =>
      chamadas.add('tocar ${audio.bytes.length}');

  @override
  Future<void> pausar() async => chamadas.add('pausar');

  @override
  Future<void> retomar() async => chamadas.add('retomar');

  @override
  Future<void> parar() async => chamadas.add('parar');

  @override
  Future<void> ir(Duration posicao) async => chamadas.add('ir');

  @override
  Stream<Duration> get posicao => const Stream.empty();

  @override
  Stream<void> get fim => fimDoAudio.stream;
}
