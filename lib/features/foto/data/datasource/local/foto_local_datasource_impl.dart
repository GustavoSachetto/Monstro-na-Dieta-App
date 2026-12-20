import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../model/foto_model.dart';
import 'foto_local_datasource.dart';

@LazySingleton(as: FotoLocalDataSource)
class FotoLocalDataSourceImpl implements FotoLocalDataSource {
  @override
  Future<Map<int, List<FotoModel>>> porDono(
    DatabaseExecutor db,
    String coluna,
  ) async {
    final linhas = await db.query(
      'foto',
      where: '$coluna IS NOT NULL',
      orderBy: 'id',
    );
    final mapa = <int, List<FotoModel>>{};
    for (final l in linhas) {
      mapa.putIfAbsent(l[coluna] as int, () => []).add(FotoModel.fromMap(l));
    }
    return mapa;
  }

  @override
  Future<FotoModel?> primeiraDoRegistro(
    DatabaseExecutor db,
    int registroId,
  ) async {
    final linhas = await db.query(
      'foto',
      where: 'registro_refeicao_id = ?',
      whereArgs: [registroId],
      limit: 1,
    );
    return linhas.isEmpty ? null : FotoModel.fromMap(linhas.first);
  }

  @override
  Future<void> inserir(
    DatabaseExecutor db,
    String coluna,
    int donoId,
    List<FotoModel> fotos,
  ) async {
    for (final f in fotos) {
      await db.insert('foto', f.toMap(coluna, donoId));
    }
  }
}
