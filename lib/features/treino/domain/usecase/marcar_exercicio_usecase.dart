import 'package:injectable/injectable.dart';

import '../../../../core/utils/datas.dart';
import '../../../../core/utils/result.dart';
import '../entity/marcacao_exercicio.dart';
import '../repository/treino_repository.dart';
import 'listar_feitos_hoje_usecase.dart';
import 'modelos_treino.dart';

@injectable
class MarcarExercicioUseCase {
  final TreinoRepository _repository;
  final ListarFeitosHojeUseCase _feitosHoje;

  const MarcarExercicioUseCase(this._repository, this._feitosHoje);

  Future<Result<MarcacaoExercicio>> call(
    int exercicioId, {
    required bool concluido,
  }) => attempt(() async {
    final exercicios = (await _repository.exercicios()).unwrap;
    final ativo = (await _repository.plano(ativo: true)).unwrap;
    final alvo = exercicios.firstWhere((e) => e.id == exercicioId);
    final treino = ativo?.treinos
        .where((t) => t.id == alvo.treinoId)
        .firstOrNull;
    bool completo(Set<int> feitos) => exercicios
        .where((e) => e.treinoId == treino!.id)
        .every((e) => feitos.contains(e.id));

    final antes = treino != null && completo((await _feitosHoje()).unwrap);
    (await _repository.marcar(
      chaveHoje(),
      exercicioId,
      concluido: concluido,
    )).unwrap;
    if (treino == null) return const MarcacaoExercicio();
    final depois = completo((await _feitosHoje()).unwrap);
    if (antes != depois) {
      (await _repository.reordenarFila(
        rotacionarFila(
          [for (final t in ativo!.treinos) t.letra],
          treino.letra,
          completo: depois,
        ),
      )).unwrap;
    }
    return MarcacaoExercicio(letra: treino.letra, completou: !antes && depois);
  });
}
