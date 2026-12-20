import 'package:injectable/injectable.dart';

import '../../domain/entity/audio.dart';
import '../../domain/repository/gravador_repository.dart';
import '../datasource/local/audio_local_datasource.dart';

@LazySingleton(as: GravadorRepository, env: [Environment.prod])
class GravadorRepositoryImpl implements GravadorRepository {
  final GravadorLocalDataSource _local;

  GravadorRepositoryImpl(this._local);

  @override
  Future<bool> iniciar() => _local.iniciar();

  @override
  Future<void> pausar() => _local.pausar();

  @override
  Future<void> retomar() => _local.retomar();

  @override
  Future<AudioGravado?> parar() => _local.parar();

  @override
  Future<void> descartar() => _local.descartar();
}
