import '../../../core/l10n/l10n.dart';

enum Objetivo {
  massa,
  gordura,
  custom;

  String get rotulo => switch (this) {
    massa => textos.objetivoMassa,
    gordura => textos.objetivoGordura,
    custom => textos.objetivoCustom,
  };
}

enum Biotipo {
  ecto(1),
  meso(0),
  endo(-0.5);

  const Biotipo(this.ajusteCarbo);
  final double ajusteCarbo;

  String get rotulo => switch (this) {
    ecto => textos.biotipoEcto,
    meso => textos.biotipoMeso,
    endo => textos.biotipoEndo,
  };

  String get dica => switch (this) {
    ecto => textos.dicaEcto,
    meso => textos.dicaMeso,
    endo => textos.dicaEndo,
  };
}

class MetaDieta {
  const MetaDieta({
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

  final int? id;
  final int usuarioId;
  final String vigenteDesde;
  final Objetivo objetivo;
  final Biotipo biotipo;
  final double pesoObjetivoKg;
  final double proteinaGKg, carboGKg, gorduraGKg;
  final int proteinaG, carboG, gorduraG, kcal;

  MetaDieta copiar({
    String? vigenteDesde,
    Objetivo? objetivo,
    Biotipo? biotipo,
    double? pesoObjetivoKg,
    double? proteinaGKg,
    double? carboGKg,
    double? gorduraGKg,
    int? proteinaG,
    int? carboG,
    int? gorduraG,
    int? kcal,
  }) => MetaDieta(
    id: id,
    usuarioId: usuarioId,
    vigenteDesde: vigenteDesde ?? this.vigenteDesde,
    objetivo: objetivo ?? this.objetivo,
    biotipo: biotipo ?? this.biotipo,
    pesoObjetivoKg: pesoObjetivoKg ?? this.pesoObjetivoKg,
    proteinaGKg: proteinaGKg ?? this.proteinaGKg,
    carboGKg: carboGKg ?? this.carboGKg,
    gorduraGKg: gorduraGKg ?? this.gorduraGKg,
    proteinaG: proteinaG ?? this.proteinaG,
    carboG: carboG ?? this.carboG,
    gorduraG: gorduraG ?? this.gorduraG,
    kcal: kcal ?? this.kcal,
  );
}
