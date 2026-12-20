import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/meta_dieta.dart';
import '../repository/dieta_repository.dart';

@injectable
class MetaAtualUseCase {
  final DietaRepository _repository;

  const MetaAtualUseCase(this._repository);

  Future<Result<MetaDieta>> call() => _repository.metaAtual();
}
