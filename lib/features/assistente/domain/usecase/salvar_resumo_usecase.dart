import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/resumo_conversa.dart';
import '../repository/assistente_repository.dart';

@injectable
class SalvarResumoUseCase {
  final AssistenteRepository _repository;

  const SalvarResumoUseCase(this._repository);

  Future<Result<void>> call(ResumoConversa resumo) =>
      _repository.salvarResumo(resumo);
}
