import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/treino_repository.dart';

@injectable
class ExcluirExercicioUseCase {
  final TreinoRepository _repository;

  const ExcluirExercicioUseCase(this._repository);

  Future<Result<void>> call(int id) => _repository.excluirExercicio(id);
}
