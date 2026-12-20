import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../foto/data/datasource/local/foto_local_datasource.dart';
import '../../model/alimento_model.dart';
import 'alimento_local_datasource.dart';

@LazySingleton(as: AlimentoLocalDataSource)
class AlimentoLocalDataSourceImpl implements AlimentoLocalDataSource {
  final Database _db;
  final FotoLocalDataSource _fotos;

  AlimentoLocalDataSourceImpl(this._db, this._fotos);

  @override
  Future<List<AlimentoModel>> listar() async {
    final fotos = await _fotos.porDono(_db, 'alimento_id');
    final linhas = await _db.query('alimento', orderBy: 'id');
    return [
      for (final l in linhas)
        AlimentoModel.fromMap(l, fotos: fotos[l['id']] ?? const []),
    ];
  }

  @override
  Future<int> salvar(AlimentoModel a) => _db.transaction((txn) async {
    if (a.id == null) {
      final id = await txn.insert('alimento', {
        'usuario_id': a.usuarioId,
        ...a.toMap(),
      });
      await _fotos.inserir(txn, 'alimento_id', id, a.fotos);
      return id;
    }
    final antes = (await txn.query(
      'alimento',
      columns: ['unidade'],
      where: 'id = ?',
      whereArgs: [a.id],
    )).first;
    await txn.update('alimento', a.toMap(), where: 'id = ?', whereArgs: [a.id]);
    if (antes['unidade'] != a.unidade) {
      await txn.update(
        'refeicao_alimento',
        {'quantidade': null},
        where: 'alimento_id = ?',
        whereArgs: [a.id],
      );
    }
    return a.id!;
  });

  @override
  Future<void> excluir(int id) => _db.transaction((txn) async {
    await txn.delete(
      'refeicao_alimento',
      where: 'alimento_id = ?',
      whereArgs: [id],
    );
    await txn.update(
      'alimento',
      {'ativo': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  });
}
