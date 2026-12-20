import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/mensagem_chat.dart';
import '../repository/assistente_repository.dart';

@injectable
class AdicionarMensagemUseCase {
  final AssistenteRepository _repository;

  const AdicionarMensagemUseCase(this._repository);

  Future<Result<void>> call(MensagemChat mensagem) =>
      _repository.adicionar(mensagem);
}
