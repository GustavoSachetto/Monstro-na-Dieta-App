import 'package:injectable/injectable.dart';

import '../../../../core/utils/datas.dart';
import '../../../../core/utils/result.dart';
import '../../../alimentos/domain/repository/alimento_repository.dart';
import '../../../dieta/domain/repository/dieta_repository.dart';
import '../entity/painel_do_dia.dart';
import '../repository/refeicao_repository.dart';
import 'montar_plano.dart';

@injectable
class ObterPainelDoDiaUseCase {
  final RefeicaoRepository _refeicoes;
  final AlimentoRepository _alimentos;
  final DietaRepository _dieta;

  const ObterPainelDoDiaUseCase(this._refeicoes, this._alimentos, this._dieta);

  Future<Result<PainelDoDia>> call() => attempt(() async {
    final refeicoes = (await _refeicoes.listar()).unwrap;
    final feitas = {
      for (final r in (await _refeicoes.registrosDoDia(chaveHoje())).unwrap)
        if (r.refeicaoId != null) r.refeicaoId!: r,
    };
    final alimentos = (await _alimentos.listar()).unwrap;
    final meta = (await _dieta.metaAtual()).unwrap;
    final kcal =
        (await _refeicoes.dia(chaveHoje())).unwrap?.kcalGastaTreino ?? 0;
    final extras = extrasDoDia(refeicoes, feitas, kcal);
    return PainelDoDia(
      refeicoes: refeicoes,
      feitas: feitas,
      alimentos: alimentos,
      meta: meta,
      kcalTreino: kcal,
      extras: extras,
      plano: montarPlano(
        refeicoes,
        alimentos.where((a) => a.ativo),
        meta,
        extras,
      ),
    );
  });
}
