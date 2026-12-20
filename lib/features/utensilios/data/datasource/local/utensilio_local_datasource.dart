import '../../model/utensilio_model.dart';

abstract class UtensilioLocalDataSource {
  Future<List<UtensilioModel>> listar();

  Future<int> salvar(UtensilioModel utensilio);

  Future<void> excluir(int id);
}
