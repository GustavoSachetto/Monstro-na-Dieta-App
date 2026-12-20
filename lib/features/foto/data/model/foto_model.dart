import 'dart:typed_data';

import '../../domain/entity/foto.dart';

class FotoModel {
  final int? id;
  final int? alimentoId;
  final int? utensilioId;
  final int? maquinaId;
  final int? registroRefeicaoId;
  final String finalidade;
  final Uint8List? dados;
  final String? url;
  final String? criadoEm;

  const FotoModel({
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

  factory FotoModel.fromMap(Map<String, Object?> linha) => FotoModel(
    id: linha['id'] as int,
    alimentoId: linha['alimento_id'] as int?,
    utensilioId: linha['utensilio_id'] as int?,
    maquinaId: linha['maquina_id'] as int?,
    registroRefeicaoId: linha['registro_refeicao_id'] as int?,
    finalidade: linha['finalidade'] as String,
    dados: linha['dados'] as Uint8List?,
    url: linha['url'] as String?,
    criadoEm: linha['criado_em'] as String,
  );

  Map<String, Object?> toMap(String coluna, int donoId) => {
    coluna: donoId,
    'finalidade': finalidade,
    'dados': dados,
    'url': url,
    'criado_em': DateTime.now().toIso8601String(),
  };

  Foto toEntity() => Foto(
    id: id,
    alimentoId: alimentoId,
    utensilioId: utensilioId,
    maquinaId: maquinaId,
    registroRefeicaoId: registroRefeicaoId,
    finalidade: FinalidadeFoto.values.byName(finalidade),
    dados: dados,
    url: url,
    criadoEm: criadoEm == null ? null : DateTime.parse(criadoEm!),
  );

  factory FotoModel.fromEntity(Foto e) => FotoModel(
    id: e.id,
    alimentoId: e.alimentoId,
    utensilioId: e.utensilioId,
    maquinaId: e.maquinaId,
    registroRefeicaoId: e.registroRefeicaoId,
    finalidade: e.finalidade.name,
    dados: e.dados,
    url: e.url,
    criadoEm: e.criadoEm?.toIso8601String(),
  );
}
