import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../foto/data/datasource/local/foto_local_datasource.dart';
import '../../model/utensilio_model.dart';
import 'utensilio_local_datasource.dart';

@LazySingleton(as: UtensilioLocalDataSource)
class UtensilioLocalDataSourceImpl implements UtensilioLocalDataSource {
  final Database _db;
  final FotoLocalDataSource _fotos;

  UtensilioLocalDataSourceImpl(this._db, this._fotos);

  @override
  Future<List<UtensilioModel>> listar() async {
    final fotos = await _fotos.porDono(_db, 'utensilio_id');
    final linhas = await _db.query('utensilio', orderBy: 'id');
    return [
      for (final l in linhas)
        UtensilioModel.fromMap(l, fotos: fotos[l['id']] ?? const []),
    ];
  }

  @override
  Future<int> salvar(UtensilioModel u) => _db.transaction((txn) async {
    if (u.id != null) {
      await txn.update(
        'utensilio',
        u.toMap(),
        where: 'id = ?',
        whereArgs: [u.id],
      );
      return u.id!;
    }
    final id = await txn.insert('utensilio', {
      'usuario_id': u.usuarioId,
      ...u.toMap(),
    });
    await _fotos.inserir(txn, 'utensilio_id', id, u.fotos);
    return id;
  });

  @override
  Future<void> excluir(int id) =>
      _db.delete('utensilio', where: 'id = ?', whereArgs: [id]);
}
