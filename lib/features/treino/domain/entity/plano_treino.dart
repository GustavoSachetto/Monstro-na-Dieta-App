import 'grupo_muscular.dart';

/// Divisão em letras. O plano ativo é o que gerou os exercícios atuais; o
/// inativo é o modelo que o usuário está configurando.
class PlanoTreino {
  const PlanoTreino({
    required this.id,
    required this.usuarioId,
    required this.modelo,
    required this.ativo,
    required this.criadoEm,
    required this.treinos,
  });

  final int id;
  final int usuarioId;
  final String modelo;
  final bool ativo;
  final DateTime criadoEm;
  final List<Treino> treinos;
}

class Treino {
  const Treino({
    this.id,
    this.planoTreinoId,
    required this.letra,
    required this.posicaoFila,
    required this.grupos,
  });

  final int? id;
  final int? planoTreinoId;
  final String letra;

  /// A menor posição é o próximo treino.
  final int posicaoFila;

  /// Tabela `treino_grupo`.
  final List<GrupoMuscular> grupos;
}
