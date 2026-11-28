enum Provedor { senha, google }

/// Quem está conectado. A senha nunca é guardada.
class Sessao {
  const Sessao({
    required this.usuarioId,
    required this.email,
    required this.provedor,
    required this.criadaEm,
  });

  final int usuarioId;
  final String email;
  final Provedor provedor;
  final DateTime criadaEm;
}
