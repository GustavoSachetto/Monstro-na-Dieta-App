enum Objetivo {
  massa('Ganho de massa'),
  gordura('Perda de gordura'),
  custom('Customizada');

  const Objetivo(this.rotulo);
  final String rotulo;
}

enum Biotipo {
  ecto(
    'Ectomorfo',
    'Magro, com dificuldade de ganhar peso: +1 g/kg de carboidrato.',
    1,
  ),
  meso(
    'Mesomorfo',
    'Atlético, ganha e perde peso com facilidade: sem ajuste.',
    0,
  ),
  endo(
    'Endomorfo',
    'Acumula gordura com facilidade: -0,5 g/kg de carboidrato.',
    -0.5,
  );

  const Biotipo(this.rotulo, this.dica, this.ajusteCarbo);
  final String rotulo;
  final String dica;
  final double ajusteCarbo;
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
