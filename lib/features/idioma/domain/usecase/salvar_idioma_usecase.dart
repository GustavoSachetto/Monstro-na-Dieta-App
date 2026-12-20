import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/idioma_repository.dart';

@injectable
class SalvarIdiomaUseCase {
  final IdiomaRepository _repository;

  const SalvarIdiomaUseCase(this._repository);

  Future<Result<void>> call(String codigo) => _repository.salvarCodigo(codigo);
}
