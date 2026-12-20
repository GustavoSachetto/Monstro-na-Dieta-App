import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/avaliacao.dart';
import '../repository/dieta_repository.dart';

@injectable
class UltimaAvaliacaoUseCase {
  final DietaRepository _repository;

  const UltimaAvaliacaoUseCase(this._repository);

  Future<Result<Avaliacao>> call() => _repository.ultimaAvaliacao();
}
