class Exercicio {
  const Exercicio({
    this.id,
    required this.usuarioId,
    this.treinoId,
    this.maquinaId,
    required this.nome,
    required this.repeticao,
    this.demonstracaoUrl,
    required this.ordem,
    this.ativo = true,
  });

  final int? id;
  final int usuarioId;
  final int? treinoId;
  final int? maquinaId;
  final String nome;
  final String repeticao;
  final String? demonstracaoUrl;
  final int ordem;
  final bool ativo;
}

class ExercicioConcluido {
  const ExercicioConcluido({
    required this.diaId,
    required this.exercicioId,
    required this.concluidoEm,
  });

  final int diaId;
  final int exercicioId;
  final DateTime concluidoEm;
}
