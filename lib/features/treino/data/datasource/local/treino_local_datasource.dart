import '../../../domain/entity/exercicio_do_modelo.dart';
import '../../model/treino_models.dart';

abstract class TreinoLocalDataSource {
  Future<List<GrupoMuscularModel>> grupos();

  Future<List<MaquinaModel>> maquinas();

  Future<void> salvarMaquina(MaquinaModel maquina);

  Future<void> excluirMaquina(int id);

  Future<PlanoTreinoModel?> plano({required bool ativo});

  Future<void> salvarModelo(Map<String, List<String>> modelo);

  Future<void> separar(
    Map<String, List<String>> modelo,
    List<ExercicioDoModelo> exercicios,
  );

  Future<void> reordenarFila(List<String> letras);

  Future<List<ExercicioModel>> exercicios();

  Future<void> salvarExercicio(ExercicioModel exercicio);

  Future<void> excluirExercicio(int id);

  Future<List<ExercicioConcluidoModel>> concluidos(String data);

  Future<void> marcar(String data, int exercicioId, {required bool concluido});

  Future<Set<String>> diasComTreino();
}
