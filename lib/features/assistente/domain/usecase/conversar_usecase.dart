import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../entity/audio.dart';
import '../entity/mensagem_chat.dart';
import '../entity/resumo_conversa.dart';
import '../repository/modelo_ia.dart';
import 'agente.dart';

@injectable
class ConversarUseCase {
  final Agente _agente;

  const ConversarUseCase(this._agente);

  bool get configurado => _agente.configurado;

  Future<Result<RespostaAgente>> call(
    List<MensagemChat> mensagens, {
    List<ResumoConversa> resumos = const [],
    Map<int, AudioGravado> audios = const {},
    required String idioma,
    required String hoje,
  }) async {
    try {
      return Success(
        await _agente.conversar(
          mensagens,
          resumos: resumos,
          audios: audios,
          idioma: idioma,
          hoje: hoje,
        ),
      );
    } on ErroIa catch (e) {
      return Error(e.failure);
    } catch (e) {
      return Error(ErrorMapper.map(e));
    }
  }
}
