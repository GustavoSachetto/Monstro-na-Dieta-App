import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/treino_repository.dart';

@injectable
class ReordenarFilaUseCase {
  final TreinoRepository _repository;

  const ReordenarFilaUseCase(this._repository);

  Future<Result<void>> call(List<String> letras) =>
      _repository.reordenarFila(letras);
}
