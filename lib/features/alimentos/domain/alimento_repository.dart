import 'alimento.dart';

abstract interface class AlimentoRepository {
  /// Todos, inclusive os excluídos (que o histórico ainda referencia).
  Future<List<Alimento>> listar();
  Future<int> salvar(Alimento alimento);
  Future<void> excluir(int id);
}
