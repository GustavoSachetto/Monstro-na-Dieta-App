import 'package:injectable/injectable.dart';

import '../../../../core/utils/datas.dart';
import '../../../../core/utils/result.dart';
import '../repository/treino_repository.dart';

@injectable
class ListarFeitosHojeUseCase {
  final TreinoRepository _repository;

  const ListarFeitosHojeUseCase(this._repository);

  Future<Result<Set<int>>> call() => attempt(
    () async => {
      for (final c in (await _repository.concluidos(chaveHoje())).unwrap)
        c.exercicioId,
    },
  );
}
