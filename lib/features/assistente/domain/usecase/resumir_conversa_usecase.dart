import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../entity/mensagem_chat.dart';
import '../repository/modelo_ia.dart';
import 'agente.dart';

@injectable
class ResumirConversaUseCase {
  final Agente _agente;

  const ResumirConversaUseCase(this._agente);

  Future<Result<String>> call(
    List<MensagemChat> trecho, {
    required String idioma,
  }) async {
    try {
      return Success(await _agente.resumir(trecho, idioma: idioma));
    } on ErroIa catch (e) {
      return Error(e.failure);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
