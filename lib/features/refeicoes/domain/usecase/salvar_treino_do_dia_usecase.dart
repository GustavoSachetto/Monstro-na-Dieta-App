import 'package:injectable/injectable.dart';

import '../../../../core/utils/datas.dart';
import '../../../../core/utils/result.dart';
import '../repository/refeicao_repository.dart';

@injectable
class SalvarTreinoDoDiaUseCase {
  final RefeicaoRepository _repository;

  const SalvarTreinoDoDiaUseCase(this._repository);

  Future<Result<void>> call(int kcal) =>
      _repository.salvarKcalTreino(chaveHoje(), kcal);
}
