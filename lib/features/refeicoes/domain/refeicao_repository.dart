import 'dia.dart';
import 'refeicao.dart';
import 'registro_refeicao.dart';

abstract interface class RefeicaoRepository {
  Future<List<Refeicao>> listar();

  /// Insere e grava os novos percentuais das demais.
  Future<void> adicionar(Refeicao nova, List<Refeicao> redistribuidas);
  Future<void> excluir(int id, List<Refeicao> redistribuidas);
  Future<void> adicionarAlimento(int refeicaoId, int alimentoId);
  Future<void> removerAlimento(int refeicaoId, int alimentoId);

  Future<Dia?> dia(String data);
  Future<void> salvarKcalTreino(String data, int kcal);

  Future<List<RegistroRefeicao>> registrosDoDia(String data);

  /// Grava o registro do dia, substituindo o da mesma refeição.
  Future<void> registrar(String data, RegistroRefeicao registro);
  Future<void> removerRegistro(int id);

  Future<List<ResumoDia>> resumoDosDias();
}
