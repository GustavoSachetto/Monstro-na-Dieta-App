import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../../core/consts/app_consts.dart';
import '../../model/sessao_model.dart';
import 'sessao_local_datasource.dart';

@LazySingleton(as: SessaoLocalDataSource)
class SessaoLocalDataSourceImpl implements SessaoLocalDataSource {
  final Database _db;

  SessaoLocalDataSourceImpl(this._db);

  @override
  Future<SessaoModel?> atual() async {
    final linhas = await _db.query('sessao', limit: 1);
    return linhas.isEmpty ? null : SessaoModel.fromMap(linhas.first);
  }

  @override
  Future<SessaoModel> abrir(String email, String provedor) async {
    await _db.transaction((txn) async {
      await txn.delete('sessao');
      await txn.insert(
        'sessao',
        SessaoModel(
          usuarioId: usuarioLocal,
          email: email,
          provedor: provedor,
          criadaEm: DateTime.now().toIso8601String(),
        ).toMap(),
      );
    });
    return (await atual())!;
  }

  @override
  Future<void> encerrar() => _db.delete('sessao');
}
