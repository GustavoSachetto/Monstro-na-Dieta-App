import 'package:injectable/injectable.dart';

import '../../../../core/utils/datas.dart';
import '../../../../core/utils/result.dart';
import '../repository/refeicao_repository.dart';

@injectable
class DesfazerRefeicaoUseCase {
  final RefeicaoRepository _repository;

  const DesfazerRefeicaoUseCase(this._repository);

  Future<Result<void>> call(int refeicaoId) => attempt(() async {
    final registros = (await _repository.registrosDoDia(chaveHoje())).unwrap;
    final registro = registros
        .where((r) => r.refeicaoId == refeicaoId)
        .firstOrNull;
    if (registro != null) {
      (await _repository.removerRegistro(registro.id!)).unwrap;
    }
  });
}
