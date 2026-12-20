import '../../../../core/utils/result.dart';

abstract interface class IdiomaRepository {
  Future<Result<String?>> obterCodigo();

  Future<Result<void>> salvarCodigo(String codigo);
}
