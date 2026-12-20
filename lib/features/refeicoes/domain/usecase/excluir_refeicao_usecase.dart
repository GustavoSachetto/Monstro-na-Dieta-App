import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/refeicao_repository.dart';
import 'regras_refeicao.dart';

@injectable
class ExcluirRefeicaoUseCase {
  final RefeicaoRepository _repository;

  const ExcluirRefeicaoUseCase(this._repository);

  Future<Result<void>> call(int refeicaoId) => attempt(() async {
    final restantes = (await _repository.listar()).unwrap.where(
      (r) => r.id != refeicaoId,
    );
    (await _repository.excluir(
      refeicaoId,
      redistribuir(restantes.toList(), 100),
    )).unwrap;
  });
}
