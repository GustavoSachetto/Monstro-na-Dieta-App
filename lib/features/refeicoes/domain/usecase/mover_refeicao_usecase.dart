import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../repository/refeicao_repository.dart';

@injectable
class MoverRefeicaoUseCase {
  final RefeicaoRepository _repository;

  const MoverRefeicaoUseCase(this._repository);

  Future<Result<void>> call(int refeicaoId, int passo) => attempt(() async {
    final ids = [for (final r in (await _repository.listar()).unwrap) r.id!];
    final de = ids.indexOf(refeicaoId);
    final para = de + passo;
    if (de < 0 || para < 0 || para >= ids.length) return;
    ids
      ..removeAt(de)
      ..insert(para, refeicaoId);
    (await _repository.reordenar(ids)).unwrap;
  });
}
