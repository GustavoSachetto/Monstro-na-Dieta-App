import '../../../../core/utils/result.dart';
import '../entity/utensilio.dart';

abstract interface class UtensilioRepository {
  Future<Result<List<Utensilio>>> listar();

  Future<Result<int>> salvar(Utensilio utensilio);

  Future<Result<void>> excluir(int id);
}
