import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/refeicao_repository.dart';

@injectable
class DefinirQuantidadeNaRefeicaoUseCase {
  final RefeicaoRepository _repository;

  const DefinirQuantidadeNaRefeicaoUseCase(this._repository);

  Future<Result<void>> call(
    int refeicaoId,
    int alimentoId,
    double? quantidade,
  ) => _repository.definirQuantidade(refeicaoId, alimentoId, quantidade);
}
