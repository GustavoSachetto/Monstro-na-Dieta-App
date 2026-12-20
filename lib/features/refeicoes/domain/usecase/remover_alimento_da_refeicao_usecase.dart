import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/refeicao_repository.dart';

@injectable
class RemoverAlimentoDaRefeicaoUseCase {
  final RefeicaoRepository _repository;

  const RemoverAlimentoDaRefeicaoUseCase(this._repository);

  Future<Result<void>> call(int refeicaoId, int alimentoId) =>
      _repository.removerAlimento(refeicaoId, alimentoId);
}
