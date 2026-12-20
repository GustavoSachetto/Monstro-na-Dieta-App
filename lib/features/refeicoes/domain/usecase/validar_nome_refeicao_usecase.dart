import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../repository/refeicao_repository.dart';

@injectable
class ValidarNomeRefeicaoUseCase {
  final RefeicaoRepository _repository;

  const ValidarNomeRefeicaoUseCase(this._repository);

  Future<Result<void>> call(String nome) => attempt(() async {
    if (nome.trim().isEmpty) {
      throw const FailureException(
        ValidationFailure(FailureCode.refeicaoNomeVazio),
      );
    }
    final existe = (await _repository.listar()).unwrap.any(
      (r) => r.nome.toLowerCase() == nome.trim().toLowerCase(),
    );
    if (existe) {
      throw const FailureException(
        ValidationFailure(FailureCode.refeicaoNomeRepetido),
      );
    }
  });
}
