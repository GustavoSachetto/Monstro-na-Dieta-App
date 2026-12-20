import '../../domain/entity/meta_dieta.dart';

class MetaDietaModel {
  final int? id;
  final int usuarioId;
  final String vigenteDesde;
  final String objetivo;
  final String biotipo;
  final double pesoObjetivoKg;
  final double proteinaGKg, carboGKg, gorduraGKg;
  final int proteinaG, carboG, gorduraG, kcal;

  const MetaDietaModel({
    this.id,
    required this.usuarioId,
    required this.vigenteDesde,
    required this.objetivo,
    required this.biotipo,
    required this.pesoObjetivoKg,
    required this.proteinaGKg,
    required this.carboGKg,
    required this.gorduraGKg,
    required this.proteinaG,
    required this.carboG,
    required this.gorduraG,
    required this.kcal,
  });

  factory MetaDietaModel.fromMap(Map<String, Object?> l) {
    double d(String c) => (l[c] as num).toDouble();
    return MetaDietaModel(
      id: l['id'] as int,
      usuarioId: l['usuario_id'] as int,
      vigenteDesde: l['vigente_desde'] as String,
      objetivo: l['objetivo'] as String,
      biotipo: l['biotipo'] as String,
      pesoObjetivoKg: d('peso_objetivo_kg'),
      proteinaGKg: d('proteina_g_kg'),
      carboGKg: d('carbo_g_kg'),
      gorduraGKg: d('gordura_g_kg'),
      proteinaG: l['proteina_g'] as int,
      carboG: l['carbo_g'] as int,
      gorduraG: l['gordura_g'] as int,
      kcal: l['kcal'] as int,
    );
  }

  Map<String, Object?> toMap() => {
    'usuario_id': usuarioId,
    'vigente_desde': vigenteDesde,
    'objetivo': objetivo,
    'biotipo': biotipo,
    'peso_objetivo_kg': pesoObjetivoKg,
    'proteina_g_kg': proteinaGKg,
    'carbo_g_kg': carboGKg,
    'gordura_g_kg': gorduraGKg,
    'proteina_g': proteinaG,
    'carbo_g': carboG,
    'gordura_g': gorduraG,
    'kcal': kcal,
  };

  MetaDieta toEntity() => MetaDieta(
    id: id,
    usuarioId: usuarioId,
    vigenteDesde: vigenteDesde,
    objetivo: Objetivo.values.byName(objetivo),
    biotipo: Biotipo.values.byName(biotipo),
    pesoObjetivoKg: pesoObjetivoKg,
    proteinaGKg: proteinaGKg,
    carboGKg: carboGKg,
    gorduraGKg: gorduraGKg,
    proteinaG: proteinaG,
    carboG: carboG,
    gorduraG: gorduraG,
    kcal: kcal,
  );

  factory MetaDietaModel.fromEntity(MetaDieta e) => MetaDietaModel(
    id: e.id,
    usuarioId: e.usuarioId,
    vigenteDesde: e.vigenteDesde,
    objetivo: e.objetivo.name,
    biotipo: e.biotipo.name,
    pesoObjetivoKg: e.pesoObjetivoKg,
    proteinaGKg: e.proteinaGKg,
    carboGKg: e.carboGKg,
    gorduraGKg: e.gorduraGKg,
    proteinaG: e.proteinaG,
    carboG: e.carboG,
    gorduraG: e.gorduraG,
    kcal: e.kcal,
  );
}
