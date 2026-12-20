import '../../model/mensagem_suporte_model.dart';

abstract class SuporteLocalDataSource {
  Future<List<MensagemSuporteModel>> mensagens();

  Future<void> adicionar(MensagemSuporteModel mensagem);
}
