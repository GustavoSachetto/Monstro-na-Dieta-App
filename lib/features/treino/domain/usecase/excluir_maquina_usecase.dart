import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/treino_repository.dart';

@injectable
class ExcluirMaquinaUseCase {
  final TreinoRepository _repository;

  const ExcluirMaquinaUseCase(this._repository);

  Future<Result<void>> call(int id) => _repository.excluirMaquina(id);
}
