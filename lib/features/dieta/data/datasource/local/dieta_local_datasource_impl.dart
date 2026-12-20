import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../../core/consts/app_consts.dart';
import '../../model/avaliacao_model.dart';
import '../../model/meta_dieta_model.dart';
import '../../model/usuario_model.dart';
import 'dieta_local_datasource.dart';

@LazySingleton(as: DietaLocalDataSource)
class DietaLocalDataSourceImpl implements DietaLocalDataSource {
  final Database _db;

  DietaLocalDataSourceImpl(this._db);

  @override
  Future<UsuarioModel> obterUsuario() async => UsuarioModel.fromMap(
    (await _db.query(
      'usuario',
      where: 'id = ?',
      whereArgs: [usuarioLocal],
    )).first,
  );

  @override
  Future<void> salvarUsuario(UsuarioModel u) =>
      _db.update('usuario', u.toMap(), where: 'id = ?', whereArgs: [u.id]);

  @override
  Future<AvaliacaoModel> ultimaAvaliacao() async => AvaliacaoModel.fromMap(
    (await _db.query(
      'avaliacao',
      where: 'usuario_id = ?',
      whereArgs: [usuarioLocal],
      orderBy: 'data DESC',
      limit: 1,
    )).first,
  );

  @override
  Future<void> salvarAvaliacao(AvaliacaoModel a) => _db.insert(
    'avaliacao',
    a.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  @override
  Future<MetaDietaModel> metaAtual() async => MetaDietaModel.fromMap(
    (await _db.query(
      'meta_dieta',
      where: 'usuario_id = ?',
      whereArgs: [usuarioLocal],
      orderBy: 'vigente_desde DESC',
      limit: 1,
    )).first,
  );

  @override
  Future<void> salvarMeta(MetaDietaModel m) => _db.insert(
    'meta_dieta',
    m.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}
