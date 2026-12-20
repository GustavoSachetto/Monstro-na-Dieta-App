import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/treino_repository.dart';

@injectable
class ListarDiasComTreinoUseCase {
  final TreinoRepository _repository;

  const ListarDiasComTreinoUseCase(this._repository);

  Future<Result<Set<String>>> call() => _repository.diasComTreino();
}
