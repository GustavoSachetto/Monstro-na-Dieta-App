import '../../../../core/utils/result.dart';
import '../entity/condicoes_aparelho.dart';

abstract interface class AparelhoRepository {
  Future<Result<CondicoesAparelho>> verificar();

  Future<Result<bool>> temInternet();

  Stream<void> get mudancasDeRede;
}
