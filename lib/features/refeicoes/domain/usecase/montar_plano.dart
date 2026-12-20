import '../../../alimentos/domain/entity/alimento.dart';
import '../../../dieta/domain/entity/meta_dieta.dart';
import 'calcular_porcoes.dart';
import '../entity/macros.dart';
import '../entity/refeicao.dart';
import '../entity/registro_refeicao.dart';
import 'regras_refeicao.dart';

/// Quanto do treino cada refeição repõe, dado o que já foi concluído.
Map<int, double> extrasDoDia(
  List<Refeicao> refeicoes,
  Map<int, RegistroRefeicao> feitas,
  int kcalTreino,
) => extraDoTreino(refeicoes, {
  for (final e in feitas.entries) e.key: e.value.kcalExtraTreino,
}, kcalTreino);

/// Porções planejadas de cada refeição para chegar na meta.
Map<int, List<RegistroItem>> montarPlano(
  List<Refeicao> refeicoes,
  Iterable<Alimento> ativos,
  MetaDieta meta,
  Map<int, double> extras,
) => {
  for (final r in refeicoes)
    r.id!: calcularPorcoes(
      [
        for (final a in ativos)
          if (r.alimentos.any((x) => x.alimentoId == a.id)) a,
      ],
      Macros(
        kcal: meta.kcal * r.percentualMeta / 100 + extras[r.id]!,
        proteina: meta.proteinaG * r.percentualMeta / 100,
        carbo: meta.carboG * r.percentualMeta / 100 + extras[r.id]! / 4,
        gordura: meta.gorduraG * r.percentualMeta / 100,
      ),
      fixas: {
        for (final x in r.alimentos)
          if (x.quantidade != null) x.alimentoId: x.quantidade!,
      },
    ),
};

/// Meta de hoje: a reposição do treino entra como carboidrato (4 kcal/g).
Macros metaComTreino(MetaDieta meta, int kcalTreino) => Macros(
  kcal: (meta.kcal + kcalTreino).toDouble(),
  proteina: meta.proteinaG.toDouble(),
  carbo: (meta.carboG + (kcalTreino / 4).round()).toDouble(),
  gordura: meta.gorduraG.toDouble(),
);
