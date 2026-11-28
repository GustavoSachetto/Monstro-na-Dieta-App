import 'package:sqflite_common/sqlite_api.dart';

import '../domain/passos.dart';

class TutorialRepositoryImpl implements TutorialRepository {
  TutorialRepositoryImpl(this._db);

  final Database _db;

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
