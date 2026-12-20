abstract class IdiomaLocalDataSource {
  Future<String?> obterCodigo();

  Future<void> salvarCodigo(String codigo);
}
