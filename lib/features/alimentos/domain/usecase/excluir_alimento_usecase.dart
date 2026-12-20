import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/alimento_repository.dart';

@injectable
class ExcluirAlimentoUseCase {
  final AlimentoRepository _repository;

  const ExcluirAlimentoUseCase(this._repository);

  Future<Result<void>> call(int id) => _repository.excluir(id);
}
