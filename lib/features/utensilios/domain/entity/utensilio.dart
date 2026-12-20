import '../../../foto/domain/entity/foto.dart';

enum TipoUtensilio { recipiente, colher }

class Utensilio {
  const Utensilio({
    this.id,
    required this.usuarioId,
    required this.tipo,
    required this.nome,
    required this.comprimento,
    required this.largura,
    required this.altura,
    required this.capacidadeMl,
    this.fotos = const [],
  });

  final int? id;
  final int usuarioId;
  final TipoUtensilio tipo;
  final String nome;
  final double comprimento, largura, altura;

  /// Peso da água na balança (1 g = 1 ml).
  final double capacidadeMl;
  final List<Foto> fotos;
}
