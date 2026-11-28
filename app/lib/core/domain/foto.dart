import 'dart:typed_data';

enum FinalidadeFoto { capa, rotulo, trena, balanca, prato }

/// Foto de um alimento, utensílio, máquina ou prato (exatamente um dono).
/// Sem API, os bytes ficam no próprio banco; `url` é reservado para o futuro.
class Foto {
  const Foto({
    this.id,
    this.alimentoId,
    this.utensilioId,
    this.maquinaId,
    this.registroRefeicaoId,
    required this.finalidade,
    this.dados,
    this.url,
    this.criadoEm,
  });

  final int? id;
  final int? alimentoId;
  final int? utensilioId;
  final int? maquinaId;
  final int? registroRefeicaoId;
  final FinalidadeFoto finalidade;
  final Uint8List? dados;
  final String? url;
  final DateTime? criadoEm;
}
