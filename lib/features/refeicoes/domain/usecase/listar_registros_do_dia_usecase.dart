import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/registro_refeicao.dart';
import '../repository/refeicao_repository.dart';

@injectable
class ListarRegistrosDoDiaUseCase {
  final RefeicaoRepository _repository;

  const ListarRegistrosDoDiaUseCase(this._repository);

  Future<Result<List<RegistroRefeicao>>> call(String data) =>
      _repository.registrosDoDia(data);
}
