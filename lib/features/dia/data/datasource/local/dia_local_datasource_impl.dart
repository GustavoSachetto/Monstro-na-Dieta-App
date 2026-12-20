import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../model/dia_model.dart';
import 'dia_local_datasource.dart';

@LazySingleton(as: DiaLocalDataSource)
class DiaLocalDataSourceImpl implements DiaLocalDataSource {
  @override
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

  @override
  Future<int> refeicoesAtivas(DatabaseExecutor db, int usuarioId) async {
    final r = await db.rawQuery(
      'SELECT COUNT(*) AS n FROM refeicao WHERE usuario_id = ? AND ativa = 1',
      [usuarioId],
    );
    return r.first['n'] as int;
  }

  @override
  Future<DiaModel?> porData(
    DatabaseExecutor db,
    int usuarioId,
    String data,
  ) async {
    final linhas = await db.query(
      'dia',
      where: 'usuario_id = ? AND data = ?',
      whereArgs: [usuarioId, data],
    );
    return linhas.isEmpty ? null : DiaModel.fromMap(linhas.first);
  }

  @override
  Future<void> atualizarPrevistasDeHoje(
    DatabaseExecutor db,
    int usuarioId,
  ) async {
    await db.update(
      'dia',
      {'refeicoes_previstas': await refeicoesAtivas(db, usuarioId)},
      where: 'usuario_id = ? AND data = ?',
      whereArgs: [usuarioId, DateTime.now().toIso8601String().substring(0, 10)],
    );
  }

  @override
  Future<void> salvarKcalTreino(
    DatabaseExecutor db,
    int usuarioId,
    String data,
    int kcal,
  ) async {
    final id = await obterOuCriar(db, usuarioId, data);
    await db.update(
      'dia',
      {'kcal_gasta_treino': kcal},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<ResumoDiaModel>> resumos(
    DatabaseExecutor db,
    int usuarioId,
  ) async {
    final linhas = await db.rawQuery(
      'SELECT d.data, d.refeicoes_previstas, d.kcal_gasta_treino, COUNT(r.id) AS n '
      'FROM dia d LEFT JOIN registro_refeicao r ON r.dia_id = d.id '
      'WHERE d.usuario_id = ? GROUP BY d.id ORDER BY d.data DESC',
      [usuarioId],
    );
    return [for (final l in linhas) ResumoDiaModel.fromMap(l)];
  }
}
