import '../../model/alimento_model.dart';

abstract class AlimentoLocalDataSource {
  Future<List<AlimentoModel>> listar();

  Future<int> salvar(AlimentoModel alimento);

  Future<void> excluir(int id);
}
