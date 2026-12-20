import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/utensilio.dart';
import '../repository/utensilio_repository.dart';

@injectable
class ListarUtensiliosUseCase {
  final UtensilioRepository _repository;

  const ListarUtensiliosUseCase(this._repository);

  Future<Result<List<Utensilio>>> call() => _repository.listar();
}
