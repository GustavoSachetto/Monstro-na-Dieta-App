import 'acao_proposta.dart';
import 'mensagem_chat.dart';

abstract interface class AssistenteRepository {
  Future<List<MensagemChat>> mensagens();
  Future<void> adicionar(MensagemChat mensagem);
  Future<void> responderAcao(
    int acaoId,
    StatusAcao status, {
    List<String>? desfazer,
  });
}
