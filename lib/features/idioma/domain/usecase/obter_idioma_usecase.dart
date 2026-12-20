import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/idioma_repository.dart';

@injectable
class ObterIdiomaUseCase {
  final IdiomaRepository _repository;

  const ObterIdiomaUseCase(this._repository);

  Future<Result<String?>> call() => _repository.obterCodigo();
}
