import 'alimento.dart';

abstract interface class AlimentoRepository {
  /// Todos, inclusive os excluídos (que o histórico ainda referencia).
  Future<List<Alimento>> listar();

  /// Sem id cria; com id atualiza os dados (as fotos ficam como estão).
  Future<int> salvar(Alimento alimento);
  Future<void> excluir(int id);
}
