import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/registro_refeicao.dart';
import '../repository/refeicao_repository.dart';

@injectable
class RegistrarRefeicaoUseCase {
  final RefeicaoRepository _repository;

  const RegistrarRefeicaoUseCase(this._repository);

  Future<Result<void>> call(String data, RegistroRefeicao registro) =>
      _repository.registrar(data, registro);
}
