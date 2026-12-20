import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/avaliacao.dart';
import '../../domain/entity/meta_dieta.dart';
import '../../domain/entity/usuario.dart';
import '../../domain/repository/dieta_repository.dart';
import '../datasource/local/dieta_local_datasource.dart';
import '../model/avaliacao_model.dart';
import '../model/meta_dieta_model.dart';
import '../model/usuario_model.dart';

const _categoria = 'dieta';

@LazySingleton(as: DietaRepository)
class DietaRepositoryImpl implements DietaRepository {
  final DietaLocalDataSource _local;

  DietaRepositoryImpl(this._local);

  @override
  Future<Result<Usuario>> obterUsuario() => ErrorMapper.guard(
    _categoria,
    () async => (await _local.obterUsuario()).toEntity(),
  );

  @override
  Future<Result<void>> salvarUsuario(Usuario usuario) => ErrorMapper.guard(
    _categoria,
    () => _local.salvarUsuario(UsuarioModel.fromEntity(usuario)),
  );

  @override
  Future<Result<Avaliacao>> ultimaAvaliacao() => ErrorMapper.guard(
    _categoria,
    () async => (await _local.ultimaAvaliacao()).toEntity(),
  );

  @override
  Future<Result<void>> salvarAvaliacao(Avaliacao avaliacao) =>
      ErrorMapper.guard(
        _categoria,
        () => _local.salvarAvaliacao(AvaliacaoModel.fromEntity(avaliacao)),
      );

  @override
  Future<Result<MetaDieta>> metaAtual() => ErrorMapper.guard(
    _categoria,
    () async => (await _local.metaAtual()).toEntity(),
  );

  @override
  Future<Result<void>> salvarMeta(MetaDieta meta) => ErrorMapper.guard(
    _categoria,
    () => _local.salvarMeta(MetaDietaModel.fromEntity(meta)),
  );
}
