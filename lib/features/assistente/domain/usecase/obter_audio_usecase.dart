import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/audio.dart';
import '../repository/assistente_repository.dart';

@injectable
class ObterAudioUseCase {
  final AssistenteRepository _repository;

  const ObterAudioUseCase(this._repository);

  Future<Result<AudioGravado?>> call(int mensagemId) =>
      _repository.audio(mensagemId);
}
