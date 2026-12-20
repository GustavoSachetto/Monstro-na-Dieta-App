import '../../../alimentos/domain/entity/alimento.dart';
import '../../../dieta/domain/entity/meta_dieta.dart';
import '../usecase/montar_plano.dart';
import 'macros.dart';
import 'refeicao.dart';
import 'registro_refeicao.dart';

class PainelDoDia {
  const PainelDoDia({
    required this.refeicoes,
    required this.feitas,
    required this.alimentos,
    required this.meta,
    required this.kcalTreino,
    required this.extras,
    required this.plano,
  });

  final List<Refeicao> refeicoes;
  final Map<int, RegistroRefeicao> feitas;
  final List<Alimento> alimentos;
  final MetaDieta meta;
  final int kcalTreino;
  final Map<int, double> extras;
  final Map<int, List<RegistroItem>> plano;

  Macros get metaDoDia => metaComTreino(meta, kcalTreino);

  Macros get consumido => Macros.somar(feitas.values.map((r) => r.total));
}
