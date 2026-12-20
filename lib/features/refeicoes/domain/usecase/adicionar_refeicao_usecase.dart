import 'package:injectable/injectable.dart';

import '../../../../core/consts/app_consts.dart';
import '../../../../core/utils/result.dart';
import '../entity/refeicao.dart';
import '../repository/refeicao_repository.dart';
import 'regras_refeicao.dart';
import 'validar_nome_refeicao_usecase.dart';

@injectable
class AdicionarRefeicaoUseCase {
  final RefeicaoRepository _repository;
  final ValidarNomeRefeicaoUseCase _validarNome;

  const AdicionarRefeicaoUseCase(this._repository, this._validarNome);

  Future<Result<void>> call(String nome, int percentual) => attempt(() async {
    (await _validarNome(nome)).unwrap;
    final refeicoes = (await _repository.listar()).unwrap;
    final pct = refeicoes.isEmpty ? 100 : percentual.clamp(1, 90);
    (await _repository.adicionar(
      Refeicao(
        usuarioId: usuarioLocal,
        nome: nome.trim(),
        percentualMeta: pct,
        ordem: refeicoes.fold(0, (m, r) => r.ordem >= m ? r.ordem + 1 : m),
      ),
      redistribuir(refeicoes, 100 - pct),
    )).unwrap;
  });
}
