import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/grupo_muscular.dart';
import '../repository/treino_repository.dart';

@injectable
class ListarGruposUseCase {
  final TreinoRepository _repository;

  const ListarGruposUseCase(this._repository);

  Future<Result<List<GrupoMuscular>>> call() => _repository.grupos();
}
