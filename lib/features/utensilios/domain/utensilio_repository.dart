import 'utensilio.dart';

abstract interface class UtensilioRepository {
  Future<List<Utensilio>> listar();

  /// Sem id cria; com id atualiza os dados (as fotos ficam como estão).
  Future<int> salvar(Utensilio utensilio);
  Future<void> excluir(int id);
}
