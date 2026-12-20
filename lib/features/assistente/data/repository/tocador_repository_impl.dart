import 'package:injectable/injectable.dart';

import '../../domain/entity/audio.dart';
import '../../domain/repository/tocador_repository.dart';
import '../datasource/local/audio_local_datasource.dart';

@LazySingleton(as: TocadorRepository, env: [Environment.prod])
class TocadorRepositoryImpl implements TocadorRepository {
  final TocadorLocalDataSource _local;

  TocadorRepositoryImpl(this._local);

  @override
  Future<void> tocar(AudioGravado audio, int id) => _local.tocar(audio, id);

  @override
  Future<void> pausar() => _local.pausar();

  @override
  Future<void> retomar() => _local.retomar();

  @override
  Future<void> parar() => _local.parar();

  @override
  Future<void> ir(Duration posicao) => _local.ir(posicao);

  @override
  Stream<Duration> get posicao => _local.posicao;

  @override
  Stream<void> get fim => _local.fim;
}
