import '../../../foto/domain/entity/foto.dart';

enum Unidade { g, ml, unidade }

class Alimento {
  const Alimento({
    this.id,
    required this.usuarioId,
    required this.nome,
    required this.qtdReferencia,
    required this.unidade,
    required this.carbo,
    required this.gordura,
    required this.proteina,
    required this.kcal,
    this.comprimento,
    this.largura,
    this.altura,
    this.gPorColherSopa,
    this.ativo = true,
    this.fotos = const [],
  });

  final int? id;
  final int usuarioId;
  final String nome;
  final double qtdReferencia;
  final Unidade unidade;
  final double carbo, gordura, proteina, kcal;
  final double? comprimento, largura, altura;
  final double? gPorColherSopa;
  final bool ativo;
  final List<Foto> fotos;

  /// Volume ocupado pela quantidade de referência, em ml (0 = não medido).
  double get volumeReferencia => unidade == Unidade.ml
      ? qtdReferencia
      : (comprimento ?? 0) * (largura ?? 0) * (altura ?? 0);

  /// Volume que 1 g, ml ou unidade ocupa.
  double get mlPorUnidade => volumeReferencia / qtdReferencia;
}
