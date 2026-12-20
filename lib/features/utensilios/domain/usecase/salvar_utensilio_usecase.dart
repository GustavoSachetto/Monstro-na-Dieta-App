import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/utensilio.dart';
import '../repository/utensilio_repository.dart';

@injectable
class SalvarUtensilioUseCase {
  final UtensilioRepository _repository;

  const SalvarUtensilioUseCase(this._repository);

  Future<Result<int>> call(Utensilio utensilio) =>
      _repository.salvar(utensilio);
}
