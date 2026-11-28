import 'dart:math';

import '../../alimentos/domain/alimento.dart';
import 'macros.dart';
import 'registro_refeicao.dart';

/// Ajusta a quantidade de cada alimento para chegar o mais perto possível da
/// meta da refeição (mínimos quadrados por coordenada, como na POC).
List<RegistroItem> calcularPorcoes(List<Alimento> alimentos, Macros meta) {
  List<double> vetor(double k, double p, double c, double g) => [k, p, c, g];
  const pesos = [2.0, 1.5, 1.0, 1.0];
  final valores = [
    for (final a in alimentos) vetor(a.kcal, a.proteina, a.carbo, a.gordura),
  ];
  final alvos = vetor(
    meta.kcal,
    meta.proteina,
    meta.carbo,
    meta.gordura,
  ).map((v) => max(v, 1.0)).toList();
  final x = List<double>.filled(alimentos.length, 1);

  for (var volta = 0; volta < 300; volta++) {
    for (var i = 0; i < alimentos.length; i++) {
      var cima = 0.0, baixo = 0.0;
      for (var n = 0; n < 4; n++) {
        var outros = 0.0;
        for (var j = 0; j < alimentos.length; j++) {
          if (j != i) outros += valores[j][n] * x[j];
        }
        final quadrado = alvos[n] * alvos[n];
        cima += pesos[n] * valores[i][n] * (alvos[n] - outros) / quadrado;
        baixo += pesos[n] * valores[i][n] * valores[i][n] / quadrado;
      }
      // entre um pouco e 3 vezes a porção de referência
      x[i] = (baixo > 0 ? cima / baixo : 1.0).clamp(0.3, 3.0);
    }
  }

  return [for (final (i, a) in alimentos.indexed) _porcao(a, x[i])];
}

RegistroItem _porcao(Alimento a, double fator) {
  // arredonda para algo que dá para medir na cozinha
  final passo = a.unidade == Unidade.unidade ? 1.0 : 5.0;
  final qtd = max(
    passo,
    (fator * a.qtdReferencia / passo).roundToDouble() * passo,
  );
  return RegistroItem(
    alimentoId: a.id,
    descricao: a.nome,
    quantidade: qtd,
    unidade: a.unidade.name,
    macros:
        Macros(
          kcal: a.kcal,
          proteina: a.proteina,
          carbo: a.carbo,
          gordura: a.gordura,
        ) *
        (qtd / a.qtdReferencia),
  );
}
