import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../../../dia/domain/entity/dia.dart';
import '../repository/refeicao_repository.dart';

@injectable
class ObterDiaUseCase {
  final RefeicaoRepository _repository;

  const ObterDiaUseCase(this._repository);

  Future<Result<Dia?>> call(String data) => _repository.dia(data);
}
