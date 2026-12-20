import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/aparelho_repository.dart';

@injectable
class VerificarInternetUseCase {
  final AparelhoRepository _repository;

  const VerificarInternetUseCase(this._repository);

  Future<Result<bool>> call() => _repository.temInternet();
}
