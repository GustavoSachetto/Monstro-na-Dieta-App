import '../../../../core/utils/result.dart';
import '../entity/exercicio.dart';
import '../entity/exercicio_do_modelo.dart';
import '../entity/grupo_muscular.dart';
import '../entity/maquina.dart';
import '../entity/plano_treino.dart';

abstract interface class TreinoRepository {
  Future<Result<List<GrupoMuscular>>> grupos();

  Future<Result<List<Maquina>>> maquinas();

  Future<Result<void>> salvarMaquina(Maquina maquina);

  Future<Result<void>> excluirMaquina(int id);

  Future<Result<PlanoTreino?>> plano({required bool ativo});

  Future<Result<void>> salvarModelo(Map<String, List<String>> modelo);

  Future<Result<void>> separar(
    Map<String, List<String>> modelo,
    List<ExercicioDoModelo> exercicios,
  );

  Future<Result<void>> reordenarFila(List<String> letras);

  Future<Result<List<Exercicio>>> exercicios();

  Future<Result<void>> salvarExercicio(Exercicio exercicio);

  Future<Result<void>> excluirExercicio(int id);

  Future<Result<List<ExercicioConcluido>>> concluidos(String data);

  Future<Result<void>> marcar(
    String data,
    int exercicioId, {
    required bool concluido,
  });

  Future<Result<Set<String>>> diasComTreino();
}
