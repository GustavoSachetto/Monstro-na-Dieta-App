import 'exercicio.dart';
import 'grupo_muscular.dart';
import 'maquina.dart';
import 'plano_treino.dart';

abstract interface class TreinoRepository {
  Future<List<GrupoMuscular>> grupos();

  Future<List<Maquina>> maquinas();
  Future<void> salvarMaquina(Maquina maquina);
  Future<void> excluirMaquina(int id);

  /// [ativo] falso devolve o modelo em configuração.
  Future<PlanoTreino?> plano({required bool ativo});
  Future<void> salvarModelo(Map<String, List<String>> modelo);

  /// Aplica o modelo: gera os exercícios a partir das máquinas.
  Future<void> separar();
  Future<void> reordenarFila(List<String> letras);

  Future<List<Exercicio>> exercicios();
  Future<void> salvarExercicio(Exercicio exercicio);
  Future<void> excluirExercicio(int id);

  Future<List<ExercicioConcluido>> concluidos(String data);
  Future<void> marcar(String data, int exercicioId, {required bool concluido});
  Future<Set<String>> diasComTreino();
}
