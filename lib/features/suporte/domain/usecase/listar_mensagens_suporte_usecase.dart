import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/mensagem_suporte.dart';
import '../repository/suporte_repository.dart';

@injectable
class ListarMensagensSuporteUseCase {
  final SuporteRepository _repository;

  const ListarMensagensSuporteUseCase(this._repository);

  Future<Result<List<MensagemSuporte>>> call() => _repository.mensagens();
}
