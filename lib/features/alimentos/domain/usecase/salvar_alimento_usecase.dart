import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/alimento.dart';
import '../repository/alimento_repository.dart';

@injectable
class SalvarAlimentoUseCase {
  final AlimentoRepository _repository;

  const SalvarAlimentoUseCase(this._repository);

  Future<Result<int>> call(Alimento alimento) => _repository.salvar(alimento);
}
