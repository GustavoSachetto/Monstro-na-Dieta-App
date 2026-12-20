import '../../../../core/utils/result.dart';
import '../entity/mensagem_suporte.dart';

abstract interface class SuporteRepository {
  Future<Result<List<MensagemSuporte>>> mensagens();

  Future<Result<void>> adicionar(MensagemSuporte mensagem);
}
