import 'package:injectable/injectable.dart';

import '../../../../alimentos/domain/repository/alimento_repository.dart';
import '../../../../dieta/domain/repository/dieta_repository.dart';
import '../../../../refeicoes/domain/repository/refeicao_repository.dart';
import '../../../../refeicoes/domain/usecase/adicionar_alimento_na_refeicao_usecase.dart';
import '../../../../refeicoes/domain/usecase/adicionar_refeicao_usecase.dart';
import '../../../../refeicoes/domain/usecase/concluir_refeicao_usecase.dart';
import '../../../../refeicoes/domain/usecase/desfazer_refeicao_usecase.dart';
import '../../../../refeicoes/domain/usecase/excluir_refeicao_usecase.dart';
import '../../../../refeicoes/domain/usecase/obter_painel_do_dia_usecase.dart';
import '../../../../refeicoes/domain/usecase/remover_alimento_da_refeicao_usecase.dart';
import '../../../../refeicoes/domain/usecase/salvar_treino_do_dia_usecase.dart';
import '../../../../refeicoes/domain/usecase/validar_nome_refeicao_usecase.dart';
import '../../../../treino/domain/repository/treino_repository.dart';
import '../../../../treino/domain/usecase/adicionar_exercicio_usecase.dart';
import '../../../../treino/domain/usecase/listar_feitos_hoje_usecase.dart';
import '../../../../treino/domain/usecase/marcar_exercicio_usecase.dart';
import '../../../../utensilios/domain/repository/utensilio_repository.dart';

/// De onde as ferramentas leem e onde gravam: repositórios e casos de uso.
@lazySingleton
class Fontes {
  const Fontes({
    required this.alimentos,
    required this.utensilios,
    required this.dieta,
    required this.refeicoes,
    required this.treino,
    required this.painel,
    required this.concluirRefeicao,
    required this.desfazerRefeicao,
    required this.validarNomeRefeicao,
    required this.adicionarRefeicao,
    required this.excluirRefeicao,
    required this.salvarTreinoDoDia,
    required this.adicionarAlimentoNaRefeicao,
    required this.removerAlimentoDaRefeicao,
    required this.marcarExercicio,
    required this.listarFeitosHoje,
    required this.adicionarExercicio,
  });

  final AlimentoRepository alimentos;
  final UtensilioRepository utensilios;
  final DietaRepository dieta;
  final RefeicaoRepository refeicoes;
  final TreinoRepository treino;
  final ObterPainelDoDiaUseCase painel;
  final ConcluirRefeicaoUseCase concluirRefeicao;
  final DesfazerRefeicaoUseCase desfazerRefeicao;
  final ValidarNomeRefeicaoUseCase validarNomeRefeicao;
  final AdicionarRefeicaoUseCase adicionarRefeicao;
  final ExcluirRefeicaoUseCase excluirRefeicao;
  final SalvarTreinoDoDiaUseCase salvarTreinoDoDia;
  final AdicionarAlimentoNaRefeicaoUseCase adicionarAlimentoNaRefeicao;
  final RemoverAlimentoDaRefeicaoUseCase removerAlimentoDaRefeicao;
  final MarcarExercicioUseCase marcarExercicio;
  final ListarFeitosHojeUseCase listarFeitosHoje;
  final AdicionarExercicioUseCase adicionarExercicio;
}
