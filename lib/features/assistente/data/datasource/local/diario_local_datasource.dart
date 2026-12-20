abstract class DiarioLocalDataSource {
  Future<List<String>> gravar(Future<void> Function() acao);

  Future<void> desfazer(List<String> registro);
}
