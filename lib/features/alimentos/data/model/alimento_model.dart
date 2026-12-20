import '../../../foto/data/model/foto_model.dart';
import '../../domain/entity/alimento.dart';

class AlimentoModel {
  final int? id;
  final int usuarioId;
  final String nome;
  final double qtdReferencia;
  final String unidade;
  final double carbo, gordura, proteina, kcal;
  final double? comprimento, largura, altura;
  final double? gPorColherSopa;
  final bool ativo;
  final List<FotoModel> fotos;

  const AlimentoModel({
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

  factory AlimentoModel.fromMap(
    Map<String, Object?> l, {
    List<FotoModel> fotos = const [],
  }) => AlimentoModel(
    id: l['id'] as int,
    usuarioId: l['usuario_id'] as int,
    nome: l['nome'] as String,
    qtdReferencia: (l['qtd_referencia'] as num).toDouble(),
    unidade: l['unidade'] as String,
    carbo: (l['carbo_g'] as num).toDouble(),
    gordura: (l['gordura_g'] as num).toDouble(),
    proteina: (l['proteina_g'] as num).toDouble(),
    kcal: (l['kcal'] as num).toDouble(),
    comprimento: (l['comprimento_cm'] as num?)?.toDouble(),
    largura: (l['largura_cm'] as num?)?.toDouble(),
    altura: (l['altura_cm'] as num?)?.toDouble(),
    gPorColherSopa: (l['g_por_colher_sopa'] as num?)?.toDouble(),
    ativo: l['ativo'] == 1,
    fotos: fotos,
  );

  Map<String, Object?> toMap() => {
    'nome': nome,
    'qtd_referencia': qtdReferencia,
    'unidade': unidade,
    'carbo_g': carbo,
    'gordura_g': gordura,
    'proteina_g': proteina,
    'kcal': kcal,
    'comprimento_cm': comprimento,
    'largura_cm': largura,
    'altura_cm': altura,
    'g_por_colher_sopa': gPorColherSopa,
  };

  Alimento toEntity() => Alimento(
    id: id,
    usuarioId: usuarioId,
    nome: nome,
    qtdReferencia: qtdReferencia,
    unidade: Unidade.values.byName(unidade),
    carbo: carbo,
    gordura: gordura,
    proteina: proteina,
    kcal: kcal,
    comprimento: comprimento,
    largura: largura,
    altura: altura,
    gPorColherSopa: gPorColherSopa,
    ativo: ativo,
    fotos: [for (final f in fotos) f.toEntity()],
  );

  factory AlimentoModel.fromEntity(Alimento e) => AlimentoModel(
    id: e.id,
    usuarioId: e.usuarioId,
    nome: e.nome,
    qtdReferencia: e.qtdReferencia,
    unidade: e.unidade.name,
    carbo: e.carbo,
    gordura: e.gordura,
    proteina: e.proteina,
    kcal: e.kcal,
    comprimento: e.comprimento,
    largura: e.largura,
    altura: e.altura,
    gPorColherSopa: e.gPorColherSopa,
    ativo: e.ativo,
    fotos: [for (final f in e.fotos) FotoModel.fromEntity(f)],
  );
}
