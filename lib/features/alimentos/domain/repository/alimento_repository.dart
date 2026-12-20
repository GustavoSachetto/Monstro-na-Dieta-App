import '../../../../core/utils/result.dart';
import '../entity/alimento.dart';

abstract interface class AlimentoRepository {
  Future<Result<List<Alimento>>> listar();

  Future<Result<int>> salvar(Alimento alimento);

  Future<Result<void>> excluir(int id);
}
