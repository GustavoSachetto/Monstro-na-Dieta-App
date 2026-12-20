import 'package:sqflite_common/sqlite_api.dart';

import '../consts/app_consts.dart';
import 'divisao_inicial.dart';
import 'schema.dart';
import 'seed.dart';

export 'database_factory_io.dart'
    if (dart.library.js_interop) 'database_factory_web.dart';

Future<Database> abrirBanco(DatabaseFactory fabrica, String caminho) {
  return fabrica.openDatabase(
    caminho,
    options: OpenDatabaseOptions(
      version: 12,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, versao) async {
        for (final sql in criarTabelas) {
          await db.execute(sql);
        }
        await semear(db);
      },
      onUpgrade: (db, antiga, nova) async {
        if (antiga < 2) await dividirExercicios(db, usuarioLocal);
        if (antiga < 3) await db.execute(criarSessao);
        if (antiga < 4) {
          await db.execute('ALTER TABLE mensagem_chat ADD COLUMN foto BLOB');
        }
        if (antiga < 5) {
          await db.execute(criarMensagemFoto);
          await db.execute(
            'INSERT INTO mensagem_foto (mensagem_id, dados) '
            'SELECT id, foto FROM mensagem_chat WHERE foto IS NOT NULL',
          );
        }
        if (antiga < 6) {
          await db.execute(
            'ALTER TABLE acao_proposta ADD COLUMN desfazer TEXT',
          );
        }
        if (antiga < 7) await db.execute(criarResumo);
        if (antiga < 8) {
          await db.execute(criarMensagemAudio);
          await db.execute(criarMensagemSuporte);
        }
        if (antiga < 9) {
          await db.execute(
            'ALTER TABLE refeicao_alimento ADD COLUMN quantidade REAL',
          );
        }
        if (antiga < 10) await db.execute(criarPreferencia);
        if (antiga < 12) {
          await db.execute('DROP TABLE IF EXISTS log_evento');
          await db.execute(criarLogEvento);
        }
      },
    ),
  );
}
