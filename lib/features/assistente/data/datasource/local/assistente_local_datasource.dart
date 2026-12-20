import '../../model/assistente_models.dart';

abstract class AssistenteLocalDataSource {
  Future<List<MensagemChatModel>> mensagens();

  Future<void> adicionar(MensagemChatModel mensagem);

  Future<AudioModel?> audio(int mensagemId);

  Future<List<ResumoConversaModel>> resumos();

  Future<void> salvarResumo(ResumoConversaModel resumo, int limite);

  Future<void> responderAcao(
    int acaoId,
    String status, {
    List<String>? desfazer,
  });
}
