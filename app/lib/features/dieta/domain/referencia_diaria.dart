import 'meta_dieta.dart';

/// Gramas por kg × peso. São pontos de partida usuais, não uma prescrição.
const _modos = {
  Objetivo.massa: {'M': (2.0, 5.0, 1.0), 'F': (1.8, 4.0, 1.0)},
  Objetivo.gordura: {'M': (2.2, 2.0, 0.8), 'F': (2.0, 1.8, 0.9)},
};

double _duasCasas(double v) => (v * 100).roundToDouble() / 100;

/// Nos objetivos prontos, os g/kg dependem de sexo e biotipo; na customizada
/// valem os do usuário. Depois calcula gramas e calorias para o peso.
MetaDieta calcularReferencia(
  MetaDieta meta, {
  required String sexo,
  required double pesoKg,
}) {
  var m = meta;
  final pronto = _modos[m.objetivo]?[sexo == 'F' ? 'F' : 'M'];
  if (pronto != null) {
    final (p, c, g) = pronto;
    m = m.copiar(
      proteinaGKg: p,
      carboGKg: _duasCasas(c + m.biotipo.ajusteCarbo),
      gorduraGKg: g,
    );
  }
  if (pesoKg <= 0) {
    return m; // peso apagado durante a digitação: mantém a meta anterior
  }
  final p = (m.proteinaGKg * pesoKg).round();
  final c = (m.carboGKg * pesoKg).round();
  final g = (m.gorduraGKg * pesoKg).round();
  return m.copiar(
    proteinaG: p,
    carboG: c,
    gorduraG: g,
    kcal: p * 4 + c * 4 + g * 9,
  );
}
