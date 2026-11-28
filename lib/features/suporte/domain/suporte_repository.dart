class MensagemSuporte {
  const MensagemSuporte({
    required this.doUsuario,
    required this.texto,
    required this.criadoEm,
  });

  final bool doUsuario;
  final String texto;
  final DateTime criadoEm;
}

abstract interface class SuporteRepository {
  Future<List<MensagemSuporte>> mensagens();
  Future<void> adicionar(MensagemSuporte mensagem);
}
