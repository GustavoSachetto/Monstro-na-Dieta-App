import 'dia.dart';
import 'refeicao.dart';
import 'registro_refeicao.dart';

abstract interface class RefeicaoRepository {
  Future<List<Refeicao>> listar();

  /// Insere e grava os novos percentuais das demais.
  Future<void> adicionar(Refeicao nova, List<Refeicao> redistribuidas);
  Future<void> excluir(int id, List<Refeicao> redistribuidas);

  /// Grava a ordem em que as refeições aparecem.
  Future<void> reordenar(List<int> ids);

  Future<void> adicionarAlimento(int refeicaoId, int alimentoId);
  Future<void> removerAlimento(int refeicaoId, int alimentoId);

  /// Nula devolve o alimento ao cálculo automático.
  Future<void> definirQuantidade(
    int refeicaoId,
    int alimentoId,
    double? quantidade,
  );

  Future<Dia?> dia(String data);
  Future<void> salvarKcalTreino(String data, int kcal);

  Future<List<RegistroRefeicao>> registrosDoDia(String data);

  /// Grava o registro do dia, substituindo o da mesma refeição.
  Future<void> registrar(String data, RegistroRefeicao registro);
  Future<void> removerRegistro(int id);

  Future<List<ResumoDia>> resumoDosDias();
}
