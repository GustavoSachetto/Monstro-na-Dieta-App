import 'package:injectable/injectable.dart';

import '../../../../core/consts/ia_consts.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entity/acao_proposta.dart';
import '../../domain/entity/audio.dart';
import '../../domain/entity/mensagem_chat.dart';
import '../../domain/entity/resumo_conversa.dart';
import '../../domain/repository/assistente_repository.dart';
import '../datasource/local/assistente_local_datasource.dart';
import '../model/assistente_models.dart';

const _categoria = 'assistente';

@LazySingleton(as: AssistenteRepository)
class AssistenteRepositoryImpl implements AssistenteRepository {
  final AssistenteLocalDataSource _local;

  AssistenteRepositoryImpl(this._local);

  @override
  Future<Result<List<MensagemChat>>> mensagens() => ErrorMapper.guard(
    _categoria,
    () async => [for (final m in await _local.mensagens()) m.toEntity()],
  );

  @override
  Future<Result<void>> adicionar(MensagemChat mensagem) => ErrorMapper.guard(
    _categoria,
    () => _local.adicionar(MensagemChatModel.fromEntity(mensagem)),
  );

  @override
  Future<Result<AudioGravado?>> audio(int mensagemId) => ErrorMapper.guard(
    _categoria,
    () async => (await _local.audio(mensagemId))?.toEntity(),
  );

  @override
  Future<Result<List<ResumoConversa>>> resumos() => ErrorMapper.guard(
    _categoria,
    () async => [for (final r in await _local.resumos()) r.toEntity()],
  );

  @override
  Future<Result<void>> salvarResumo(ResumoConversa resumo) => ErrorMapper.guard(
    _categoria,
    () => _local.salvarResumo(
      ResumoConversaModel.fromEntity(resumo),
      IaConsts.maximoDeResumos,
    ),
  );

  @override
  Future<Result<void>> responderAcao(
    int acaoId,
    StatusAcao status, {
    List<String>? desfazer,
  }) => ErrorMapper.guard(
    _categoria,
    () => _local.responderAcao(acaoId, status.name, desfazer: desfazer),
  );
}
