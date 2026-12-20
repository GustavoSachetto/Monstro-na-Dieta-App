import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../entity/acao_proposta.dart';
import 'agente.dart';
import 'ferramenta.dart';

@injectable
class DesfazerAcaoUseCase {
  final Agente _agente;

  const DesfazerAcaoUseCase(this._agente);

  Future<Result<void>> call(AcaoProposta acao) async {
    try {
      await _agente.desfazer(acao);
      return const Success(null);
    } on ErroFerramenta catch (e) {
      return Error(e.failure);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
