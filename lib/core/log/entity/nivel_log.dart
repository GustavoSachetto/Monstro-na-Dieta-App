enum NivelLog {
  sucesso,
  erro;

  static NivelLog ler(String nome) =>
      NivelLog.values.asNameMap()[nome] ?? NivelLog.erro;
}
