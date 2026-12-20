import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/mensagem_chat.dart';
import '../repository/assistente_repository.dart';

@injectable
class ListarMensagensUseCase {
  final AssistenteRepository _repository;

  const ListarMensagensUseCase(this._repository);

  Future<Result<List<MensagemChat>>> call() => _repository.mensagens();
}
