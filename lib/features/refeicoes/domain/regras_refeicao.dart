import 'dart:math';

import 'refeicao.dart';

/// Redistribui os percentuais para somarem [total], mantendo a proporção.
List<Refeicao> redistribuir(List<Refeicao> refeicoes, int total) {
  if (refeicoes.isEmpty) return const [];
  final soma = refeicoes.fold(0, (t, r) => t + r.percentualMeta);
  final novos = [
    for (final r in refeicoes)
      soma > 0
          ? (r.percentualMeta * total / soma).round()
          : (total / refeicoes.length).round(),
  ];
  // a sobra do arredondamento vai para a maior
  var maior = 0;
  for (var i = 1; i < novos.length; i++) {
    if (novos[i] > novos[maior]) maior = i;
  }
  novos[maior] += total - novos.fold(0, (t, v) => t + v);
  return [
    for (final (i, r) in refeicoes.indexed) r.copiar(percentualMeta: novos[i]),
  ];
}

/// Divide as calorias do treino: o que as concluídas já repuseram fica com
/// elas; o restante vai para as pendentes, na proporção de cada uma.
Map<int, double> extraDoTreino(
  List<Refeicao> refeicoes,
  Map<int, double> jaRepostoPorConcluida,
  int kcalTreino,
) {
  final usado = jaRepostoPorConcluida.values.fold(0.0, (t, v) => t + v);
  final resta = max(0.0, kcalTreino - usado);
  final pendente = refeicoes
      .where((r) => !jaRepostoPorConcluida.containsKey(r.id))
      .fold(0, (t, r) => t + r.percentualMeta);
  return {
    for (final r in refeicoes)
      r.id!:
          jaRepostoPorConcluida[r.id] ??
          (pendente > 0 ? resta * r.percentualMeta / pendente : 0),
  };
}
