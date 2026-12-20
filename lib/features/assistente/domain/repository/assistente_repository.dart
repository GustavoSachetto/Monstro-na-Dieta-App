import '../../../../core/utils/result.dart';
import '../entity/acao_proposta.dart';
import '../entity/audio.dart';
import '../entity/mensagem_chat.dart';
import '../entity/resumo_conversa.dart';

abstract interface class AssistenteRepository {
  Future<Result<List<MensagemChat>>> mensagens();

  Future<Result<void>> adicionar(MensagemChat mensagem);

  Future<Result<AudioGravado?>> audio(int mensagemId);

  Future<Result<List<ResumoConversa>>> resumos();

  Future<Result<void>> salvarResumo(ResumoConversa resumo);

  Future<Result<void>> responderAcao(
    int acaoId,
    StatusAcao status, {
    List<String>? desfazer,
  });
}
