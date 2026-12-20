import 'package:injectable/injectable.dart';

import '../../../../core/utils/result.dart';
import '../entity/exercicio_do_modelo.dart';
import '../repository/treino_repository.dart';
import 'modelos_treino.dart';

@injectable
class SepararTreinoUseCase {
  final TreinoRepository _repository;

  const SepararTreinoUseCase(this._repository);

  Future<Result<void>> call() => attempt(() async {
    final rascunho = (await _repository.plano(ativo: false)).unwrap!;
    final catalogo = (await _repository.maquinas()).unwrap;
    final letras = rascunho.treinos.toList()
      ..sort((a, b) => a.letra.compareTo(b.letra));
    final modelo = {
      for (final t in letras) t.letra: [for (final g in t.grupos) g.nome],
    };
    final exercicios = <ExercicioDoModelo>[];
    var ordem = 0;
    for (final e in modelo.entries) {
      for (final grupo in e.value) {
        for (final m in catalogo.where((m) => m.grupo.nome == grupo)) {
          exercicios.add(
            ExercicioDoModelo(
              letra: e.key,
              maquinaId: m.id,
              nome: m.nome,
              repeticao: repeticaoPadrao(grupo),
              ordem: ordem++,
            ),
          );
        }
      }
    }
    (await _repository.separar(modelo, exercicios)).unwrap;
  });
}
