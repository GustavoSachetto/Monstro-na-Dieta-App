import '../../../../core/utils/result.dart';
import '../../../dia/domain/entity/dia.dart';
import '../entity/refeicao.dart';
import '../entity/registro_refeicao.dart';

abstract interface class RefeicaoRepository {
  Future<Result<List<Refeicao>>> listar();

  Future<Result<void>> adicionar(Refeicao nova, List<Refeicao> redistribuidas);

  Future<Result<void>> excluir(int id, List<Refeicao> redistribuidas);

  Future<Result<void>> reordenar(List<int> ids);

  Future<Result<void>> adicionarAlimento(int refeicaoId, int alimentoId);

  Future<Result<void>> removerAlimento(int refeicaoId, int alimentoId);

  Future<Result<void>> definirQuantidade(
    int refeicaoId,
    int alimentoId,
    double? quantidade,
  );

  Future<Result<Dia?>> dia(String data);

  Future<Result<void>> salvarKcalTreino(String data, int kcal);

  Future<Result<List<RegistroRefeicao>>> registrosDoDia(String data);

  Future<Result<void>> registrar(String data, RegistroRefeicao registro);

  Future<Result<void>> removerRegistro(int id);

  Future<Result<List<ResumoDia>>> resumoDosDias();
}
