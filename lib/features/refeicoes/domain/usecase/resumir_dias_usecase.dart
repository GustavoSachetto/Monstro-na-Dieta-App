import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../../../dia/domain/entity/dia.dart';
import '../repository/refeicao_repository.dart';

@injectable
class ResumirDiasUseCase {
  final RefeicaoRepository _repository;

  const ResumirDiasUseCase(this._repository);

  Future<Result<List<ResumoDia>>> call() => _repository.resumoDosDias();
}
