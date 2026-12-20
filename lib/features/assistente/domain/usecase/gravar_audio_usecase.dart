import 'package:injectable/injectable.dart';

import '../entity/audio.dart';
import '../repository/gravador_repository.dart';

@injectable
class GravarAudioUseCase {
  final GravadorRepository _gravador;

  const GravarAudioUseCase(this._gravador);

  Future<bool> iniciar() => _gravador.iniciar();

  Future<void> pausar() => _gravador.pausar();

  Future<void> retomar() => _gravador.retomar();

  Future<AudioGravado?> parar() => _gravador.parar();

  Future<void> descartar() => _gravador.descartar();
}
