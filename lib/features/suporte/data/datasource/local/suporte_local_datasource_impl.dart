import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../../core/consts/app_consts.dart';
import '../../model/mensagem_suporte_model.dart';
import 'suporte_local_datasource.dart';

@LazySingleton(as: SuporteLocalDataSource)
class SuporteLocalDataSourceImpl implements SuporteLocalDataSource {
  final Database _db;

  SuporteLocalDataSourceImpl(this._db);

  @override
  Future<List<MensagemSuporteModel>> mensagens() async => [
    for (final l in await _db.query(
      'mensagem_suporte',
      where: 'usuario_id = ?',
      whereArgs: [usuarioLocal],
      orderBy: 'id',
    ))
      MensagemSuporteModel.fromMap(l),
  ];

  @override
  Future<void> adicionar(MensagemSuporteModel mensagem) =>
      _db.insert('mensagem_suporte', mensagem.toMap(usuarioLocal));
}
