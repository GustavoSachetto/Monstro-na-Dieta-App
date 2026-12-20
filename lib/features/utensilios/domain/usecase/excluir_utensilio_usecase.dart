import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/utensilio_repository.dart';

@injectable
class ExcluirUtensilioUseCase {
  final UtensilioRepository _repository;

  const ExcluirUtensilioUseCase(this._repository);

  Future<Result<void>> call(int id) => _repository.excluir(id);
}
