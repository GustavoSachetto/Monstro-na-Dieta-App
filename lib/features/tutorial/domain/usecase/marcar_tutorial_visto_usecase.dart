import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/tutorial_repository.dart';

@injectable
class MarcarTutorialVistoUseCase {
  final TutorialRepository _repository;

  const MarcarTutorialVistoUseCase(this._repository);

  Future<Result<void>> call() => _repository.marcarVisto();
}
