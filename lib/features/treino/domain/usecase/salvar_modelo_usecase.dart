import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/treino_repository.dart';

@injectable
class SalvarModeloUseCase {
  final TreinoRepository _repository;

  const SalvarModeloUseCase(this._repository);

  Future<Result<void>> call(Map<String, List<String>> modelo) =>
      _repository.salvarModelo(modelo);
}
