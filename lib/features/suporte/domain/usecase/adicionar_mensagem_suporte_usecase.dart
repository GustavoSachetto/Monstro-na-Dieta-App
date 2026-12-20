import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/mensagem_suporte.dart';
import '../repository/suporte_repository.dart';

@injectable
class AdicionarMensagemSuporteUseCase {
  final SuporteRepository _repository;

  const AdicionarMensagemSuporteUseCase(this._repository);

  Future<Result<void>> call(MensagemSuporte mensagem) =>
      _repository.adicionar(mensagem);
}
