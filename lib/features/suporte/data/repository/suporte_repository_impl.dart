import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/mensagem_suporte.dart';
import '../../domain/repository/suporte_repository.dart';
import '../datasource/local/suporte_local_datasource.dart';
import '../model/mensagem_suporte_model.dart';

const _categoria = 'suporte';

@LazySingleton(as: SuporteRepository)
class SuporteRepositoryImpl implements SuporteRepository {
  final SuporteLocalDataSource _local;

  SuporteRepositoryImpl(this._local);

  @override
  Future<Result<List<MensagemSuporte>>> mensagens() => ErrorMapper.guard(
    _categoria,
    () async => [for (final m in await _local.mensagens()) m.toEntity()],
  );

  @override
  Future<Result<void>> adicionar(MensagemSuporte mensagem) => ErrorMapper.guard(
    _categoria,
    () => _local.adicionar(MensagemSuporteModel.fromEntity(mensagem)),
  );
}
