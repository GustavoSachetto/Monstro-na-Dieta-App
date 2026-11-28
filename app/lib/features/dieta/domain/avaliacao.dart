class Avaliacao {
  const Avaliacao({
    this.id,
    required this.usuarioId,
    required this.data,
    required this.alturaCm,
    required this.pesoKg,
  });

  final int? id;
  final int usuarioId;

  /// `AAAA-MM-DD`.
  final String data;
  final double alturaCm, pesoKg;
}
