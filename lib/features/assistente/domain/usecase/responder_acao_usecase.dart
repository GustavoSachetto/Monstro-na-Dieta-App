import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/acao_proposta.dart';
import '../repository/assistente_repository.dart';

@injectable
class ResponderAcaoUseCase {
  final AssistenteRepository _repository;

  const ResponderAcaoUseCase(this._repository);

  Future<Result<void>> call(
    int acaoId,
    StatusAcao status, {
    List<String>? desfazer,
  }) => _repository.responderAcao(acaoId, status, desfazer: desfazer);
}
