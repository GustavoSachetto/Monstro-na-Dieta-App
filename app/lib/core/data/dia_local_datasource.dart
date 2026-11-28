import 'package:sqflite_common/sqlite_api.dart';

/// A linha do dia é compartilhada por refeições e treino.
class DiaLocalDatasource {
  Future<int> obterOuCriar(
    DatabaseExecutor db,
    int usuarioId,
    String data,
  ) async {
    final linhas = await db.query(
      'dia',
      columns: ['id'],
      where: 'usuario_id = ? AND data = ?',
      whereArgs: [usuarioId, data],
    );
    if (linhas.isNotEmpty) return linhas.first['id'] as int;
    return db.insert('dia', {
      'usuario_id': usuarioId,
      'data': data,
      'refeicoes_previstas': await refeicoesAtivas(db, usuarioId),
      'kcal_gasta_treino': 0,
    });
  }

  Future<int> refeicoesAtivas(DatabaseExecutor db, int usuarioId) async {
    final r = await db.rawQuery(
      'SELECT COUNT(*) AS n FROM refeicao WHERE usuario_id = ? AND ativa = 1',
      [usuarioId],
    );
    return r.first['n'] as int;
  }
}
