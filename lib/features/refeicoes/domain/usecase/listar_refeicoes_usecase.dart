import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/refeicao.dart';
import '../repository/refeicao_repository.dart';

@injectable
class ListarRefeicoesUseCase {
  final RefeicaoRepository _repository;

  const ListarRefeicoesUseCase(this._repository);

  Future<Result<List<Refeicao>>> call() => _repository.listar();
}
