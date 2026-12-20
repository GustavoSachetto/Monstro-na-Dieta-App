import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/tutorial_repository.dart';

@injectable
class VerificarTutorialVistoUseCase {
  final TutorialRepository _repository;

  const VerificarTutorialVistoUseCase(this._repository);

  Future<Result<bool>> call() => _repository.visto();
}
