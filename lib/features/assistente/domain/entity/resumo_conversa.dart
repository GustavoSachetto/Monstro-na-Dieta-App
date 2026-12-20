import '../../../../core/consts/ia_consts.dart';
import 'mensagem_chat.dart';

/// Memória de um trecho antigo da conversa.
class ResumoConversa {
  const ResumoConversa({required this.texto, required this.ateMensagemId});

  final String texto;

  /// Última mensagem coberta por este resumo.
  final int ateMensagemId;
}

/// Das mensagens ainda sem resumo, as que já devem virar um. Vazio enquanto
/// couberem no contexto; depois sobram as mais recentes, a partir de uma fala
/// do usuário.
List<MensagemChat> blocoAResumir(List<MensagemChat> novas) {
  if (novas.length <= IaConsts.mensagensDeContexto) return const [];
  var corte = novas.length - IaConsts.mensagensMantidas;
  while (corte > 0 && novas[corte].autor != Autor.usuario) {
    corte--;
  }
  if (corte == 0 || novas.length - corte > IaConsts.mensagensDeContexto) {
    corte = novas.length - 1;
  }
  return novas.sublist(0, corte);
}
