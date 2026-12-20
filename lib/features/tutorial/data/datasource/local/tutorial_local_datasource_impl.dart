import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import 'tutorial_local_datasource.dart';

@LazySingleton(as: TutorialLocalDataSource)
class TutorialLocalDataSourceImpl implements TutorialLocalDataSource {
  final Database _db;

  TutorialLocalDataSourceImpl(this._db);

  static const _chave = 'tutorial_visto';

  @override
  Future<bool> visto() async => (await _db.query(
    'preferencia',
    where: 'chave = ?',
    whereArgs: [_chave],
  )).isNotEmpty;

  @override
  Future<void> marcarVisto() => _db.insert('preferencia', {
    'chave': _chave,
    'valor': '1',
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}
