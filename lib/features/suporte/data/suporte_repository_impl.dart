import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/domain/usuario_local.dart';
import '../domain/suporte_repository.dart';

/// Ainda não há servidor: a conversa fica só no aparelho.
class SuporteRepositoryImpl implements SuporteRepository {
  SuporteRepositoryImpl(this._db);

  final Database _db;

  @override
  Future<List<MensagemSuporte>> mensagens() async => [
    for (final l in await _db.query(
      'mensagem_suporte',
      where: 'usuario_id = ?',
      whereArgs: [usuarioLocal],
      orderBy: 'id',
    ))
      MensagemSuporte(
        doUsuario: l['do_usuario'] == 1,
        texto: l['texto'] as String,
        criadoEm: DateTime.parse(l['criado_em'] as String),
      ),
  ];

  @override
  Future<void> adicionar(MensagemSuporte m) => _db.insert('mensagem_suporte', {
    'usuario_id': usuarioLocal,
    'do_usuario': m.doUsuario ? 1 : 0,
    'texto': m.texto,
    'criado_em': m.criadoEm.toIso8601String(),
  });
}
