import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import 'idioma_local_datasource.dart';

@LazySingleton(as: IdiomaLocalDataSource)
class IdiomaLocalDataSourceImpl implements IdiomaLocalDataSource {
  final Database _db;

  IdiomaLocalDataSourceImpl(this._db);

  static const _chave = 'idioma';

  @override
  Future<String?> obterCodigo() async {
    final linhas = await _db.query(
      'preferencia',
      where: 'chave = ?',
      whereArgs: [_chave],
    );
    return linhas.firstOrNull?['valor'] as String?;
  }

  @override
  Future<void> salvarCodigo(String codigo) => _db.insert('preferencia', {
    'chave': _chave,
    'valor': codigo,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}
