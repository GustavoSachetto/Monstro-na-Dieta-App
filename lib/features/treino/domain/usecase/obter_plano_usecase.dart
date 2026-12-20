import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/plano_treino.dart';
import '../repository/treino_repository.dart';

@injectable
class ObterPlanoUseCase {
  final TreinoRepository _repository;

  const ObterPlanoUseCase(this._repository);

  Future<Result<PlanoTreino?>> call({required bool ativo}) =>
      _repository.plano(ativo: ativo);
}
