/// Grava o que uma ação mudou, para poder voltar atrás.
abstract interface class DiarioAlteracoes {
  /// Executa [acao] e devolve o registro que a reverte. Se ela falhar no meio,
  /// o que já tinha sido feito é revertido antes de o erro subir.
  Future<List<String>> gravar(Future<void> Function() acao);

  Future<void> desfazer(List<String> registro);
}
