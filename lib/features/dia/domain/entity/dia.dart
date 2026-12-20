class Dia {
  const Dia({
    this.id,
    required this.usuarioId,
    required this.data,
    required this.refeicoesPrevistas,
    this.kcalGastaTreino = 0,
  });

  final int? id;
  final int usuarioId;
  final String data;
  final int refeicoesPrevistas;
  final int kcalGastaTreino;
}

/// Situação de um dia nos calendários.
class ResumoDia {
  const ResumoDia({
    required this.data,
    required this.concluidas,
    required this.previstas,
    required this.kcalTreino,
  });

  final String data;
  final int concluidas, previstas, kcalTreino;

  bool get cumprido => concluidas > 0 && concluidas >= previstas;
  bool get parcial => concluidas > 0 && !cumprido;
}
