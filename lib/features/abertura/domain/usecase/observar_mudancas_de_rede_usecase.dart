import 'package:injectable/injectable.dart';

import '../repository/aparelho_repository.dart';

@injectable
class ObservarMudancasDeRedeUseCase {
  final AparelhoRepository _repository;

  const ObservarMudancasDeRedeUseCase(this._repository);

  Stream<void> call() => _repository.mudancasDeRede;
}
