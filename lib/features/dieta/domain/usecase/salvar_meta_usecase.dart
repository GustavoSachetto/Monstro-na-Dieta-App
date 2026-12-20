import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/meta_dieta.dart';
import '../repository/dieta_repository.dart';

@injectable
class SalvarMetaUseCase {
  final DietaRepository _repository;

  const SalvarMetaUseCase(this._repository);

  Future<Result<void>> call(MetaDieta meta) => _repository.salvarMeta(meta);
}
