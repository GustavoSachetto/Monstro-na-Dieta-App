import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/alimento.dart';
import '../repository/alimento_repository.dart';

@injectable
class ListarAlimentosUseCase {
  final AlimentoRepository _repository;

  const ListarAlimentosUseCase(this._repository);

  Future<Result<List<Alimento>>> call() => _repository.listar();
}
