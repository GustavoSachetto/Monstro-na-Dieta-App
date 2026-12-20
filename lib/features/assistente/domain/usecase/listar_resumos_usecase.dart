import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/resumo_conversa.dart';
import '../repository/assistente_repository.dart';

@injectable
class ListarResumosUseCase {
  final AssistenteRepository _repository;

  const ListarResumosUseCase(this._repository);

  Future<Result<List<ResumoConversa>>> call() => _repository.resumos();
}
