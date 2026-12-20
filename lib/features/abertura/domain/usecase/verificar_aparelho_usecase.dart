import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/condicoes_aparelho.dart';
import '../repository/aparelho_repository.dart';

@injectable
class VerificarAparelhoUseCase {
  final AparelhoRepository _repository;

  const VerificarAparelhoUseCase(this._repository);

  Future<Result<CondicoesAparelho>> call() => _repository.verificar();
}
