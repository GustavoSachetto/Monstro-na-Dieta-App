import '../../../alimentos/domain/alimento_repository.dart';
import '../../../dieta/domain/dieta_repository.dart';
import '../../../refeicoes/domain/refeicao_repository.dart';
import '../../../refeicoes/domain/servico_refeicoes.dart';
import '../../../treino/domain/servico_treino.dart';
import '../../../utensilios/domain/utensilio_repository.dart';

/// De onde as ferramentas leem e onde gravam: repositórios e serviços.
class Fontes {
  const Fontes({
    required this.alimentos,
    required this.utensilios,
    required this.dieta,
    required this.refeicoes,
    required this.servicoRefeicoes,
    required this.treino,
  });

  final AlimentoRepository alimentos;
  final UtensilioRepository utensilios;
  final DietaRepository dieta;
  final RefeicaoRepository refeicoes;
  final ServicoRefeicoes servicoRefeicoes;
  final ServicoTreino treino;
}
