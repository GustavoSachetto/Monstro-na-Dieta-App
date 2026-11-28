class Macros {
  const Macros({
    this.kcal = 0,
    this.proteina = 0,
    this.carbo = 0,
    this.gordura = 0,
  });

  final double kcal, proteina, carbo, gordura;

  Macros operator +(Macros o) => Macros(
    kcal: kcal + o.kcal,
    proteina: proteina + o.proteina,
    carbo: carbo + o.carbo,
    gordura: gordura + o.gordura,
  );

  Macros operator *(double fator) => Macros(
    kcal: kcal * fator,
    proteina: proteina * fator,
    carbo: carbo * fator,
    gordura: gordura * fator,
  );

  static Macros somar(Iterable<Macros> itens) =>
      itens.fold(const Macros(), (t, m) => t + m);
}
