import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/exercicio.dart';
import '../repository/treino_repository.dart';

@injectable
class ListarExerciciosConcluidosUseCase {
  final TreinoRepository _repository;

  const ListarExerciciosConcluidosUseCase(this._repository);

  Future<Result<List<ExercicioConcluido>>> call(String data) =>
      _repository.concluidos(data);
}
