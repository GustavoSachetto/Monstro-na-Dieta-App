import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/maquina.dart';
import '../repository/treino_repository.dart';

@injectable
class ListarMaquinasUseCase {
  final TreinoRepository _repository;

  const ListarMaquinasUseCase(this._repository);

  Future<Result<List<Maquina>>> call() => _repository.maquinas();
}
