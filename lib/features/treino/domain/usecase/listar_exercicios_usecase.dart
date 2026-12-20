import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/exercicio.dart';
import '../repository/treino_repository.dart';

@injectable
class ListarExerciciosUseCase {
  final TreinoRepository _repository;

  const ListarExerciciosUseCase(this._repository);

  Future<Result<List<Exercicio>>> call() => _repository.exercicios();
}
