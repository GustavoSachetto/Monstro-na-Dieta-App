import 'acao_proposta.dart';
import 'audio.dart';
import 'mensagem_chat.dart';
import 'resumo_conversa.dart';

abstract interface class AssistenteRepository {
  Future<List<MensagemChat>> mensagens();
  Future<void> adicionar(MensagemChat mensagem);
  Future<AudioGravado?> audio(int mensagemId);

  /// Do mais antigo para o mais novo.
  Future<List<ResumoConversa>> resumos();
  Future<void> salvarResumo(ResumoConversa resumo);
  Future<void> responderAcao(
    int acaoId,
    StatusAcao status, {
    List<String>? desfazer,
  });
}
