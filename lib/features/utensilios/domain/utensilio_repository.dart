import 'utensilio.dart';

abstract interface class UtensilioRepository {
  Future<List<Utensilio>> listar();
  Future<int> salvar(Utensilio utensilio);
  Future<void> excluir(int id);
}
