import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/avaliacao.dart';
import '../repository/dieta_repository.dart';

@injectable
class SalvarAvaliacaoUseCase {
  final DietaRepository _repository;

  const SalvarAvaliacaoUseCase(this._repository);

  Future<Result<void>> call(Avaliacao avaliacao) =>
      _repository.salvarAvaliacao(avaliacao);
}
