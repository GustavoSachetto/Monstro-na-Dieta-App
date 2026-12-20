import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/refeicao_repository.dart';

@injectable
class AdicionarAlimentoNaRefeicaoUseCase {
  final RefeicaoRepository _repository;

  const AdicionarAlimentoNaRefeicaoUseCase(this._repository);

  Future<Result<void>> call(int refeicaoId, int alimentoId) =>
      _repository.adicionarAlimento(refeicaoId, alimentoId);
}
