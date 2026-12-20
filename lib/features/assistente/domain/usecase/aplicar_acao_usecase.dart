import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../entity/acao_proposta.dart';
import 'agente.dart';
import 'ferramenta.dart';

@injectable
class AplicarAcaoUseCase {
  final Agente _agente;

  const AplicarAcaoUseCase(this._agente);

  Future<Result<List<String>>> call(AcaoProposta acao) async {
    try {
      return Success(await _agente.aplicar(acao));
    } on ErroFerramenta catch (e) {
      return Error(e.failure);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
