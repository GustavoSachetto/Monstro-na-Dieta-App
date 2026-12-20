import '../../../../dia/data/model/dia_model.dart';
import '../../model/refeicao_model.dart';
import '../../model/registro_refeicao_model.dart';

abstract class RefeicaoLocalDataSource {
  Future<List<RefeicaoModel>> listar();

  Future<void> adicionar(
    RefeicaoModel nova,
    List<RefeicaoModel> redistribuidas,
  );

  Future<void> excluir(int id, List<RefeicaoModel> redistribuidas);

  Future<void> reordenar(List<int> ids);

  Future<void> adicionarAlimento(int refeicaoId, int alimentoId);

  Future<void> removerAlimento(int refeicaoId, int alimentoId);

  Future<void> definirQuantidade(
    int refeicaoId,
    int alimentoId,
    double? quantidade,
  );

  Future<DiaModel?> dia(String data);

  Future<void> salvarKcalTreino(String data, int kcal);

  Future<List<RegistroRefeicaoModel>> registrosDoDia(String data);

  Future<void> registrar(String data, RegistroRefeicaoModel registro);

  Future<void> removerRegistro(int id);

  Future<List<ResumoDiaModel>> resumoDosDias();
}
