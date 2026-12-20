import 'package:injectable/injectable.dart';

import '../../../../core/utils/datas.dart';
import '../../../../core/utils/result.dart';
import '../entity/macros.dart';
import '../entity/registro_refeicao.dart';
import '../repository/refeicao_repository.dart';
import 'obter_painel_do_dia_usecase.dart';

@injectable
class ConcluirRefeicaoUseCase {
  final RefeicaoRepository _repository;
  final ObterPainelDoDiaUseCase _painel;

  const ConcluirRefeicaoUseCase(this._repository, this._painel);

  Future<Result<void>> call(int refeicaoId) => attempt(() async {
    final p = (await _painel()).unwrap;
    final r = p.refeicoes.firstWhere((r) => r.id == refeicaoId);
    final itens = p.plano[refeicaoId]!;
    (await _repository.registrar(
      chaveHoje(),
      RegistroRefeicao(
        refeicaoId: r.id,
        nomeRefeicao: r.nome,
        origem: Origem.planejada,
        kcalExtraTreino: p.extras[refeicaoId] ?? 0,
        total: Macros.somar(itens.map((i) => i.macros)),
        concluidaEm: DateTime.now(),
        itens: itens,
      ),
    )).unwrap;
  });
}
