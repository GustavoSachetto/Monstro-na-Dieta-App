import 'package:sqflite_common/sqlite_api.dart';

import '../domain/usuario_local.dart';
import 'divisao_inicial.dart';
import 'schema.dart';
import 'seed.dart';

export 'database_factory_io.dart'
    if (dart.library.js_interop) 'database_factory_web.dart';

Future<Database> abrirBanco(DatabaseFactory fabrica, String caminho) {
  return fabrica.openDatabase(
    caminho,
    options: OpenDatabaseOptions(
      version: 10,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, versao) async {
        for (final sql in criarTabelas) {
          await db.execute(sql);
        }
        await semear(db);
      },
      // versão 2: bancos já criados ganham o treino dividido em A, B e C
      onUpgrade: (db, antiga, nova) async {
        if (antiga < 2) await dividirExercicios(db, usuarioLocal);
        // versão 3: login
        if (antiga < 3) await db.execute(criarSessao);
        // versão 4: foto no chat
        if (antiga < 4) {
          await db.execute('ALTER TABLE mensagem_chat ADD COLUMN foto BLOB');
        }
        // versão 5: várias fotos por mensagem (a coluna antiga fica sem uso)
        if (antiga < 5) {
          await db.execute(criarMensagemFoto);
          await db.execute(
            'INSERT INTO mensagem_foto (mensagem_id, dados) '
            'SELECT id, foto FROM mensagem_chat WHERE foto IS NOT NULL',
          );
        }
        // versão 6: desfazer propostas
        if (antiga < 6) {
          await db.execute(
            'ALTER TABLE acao_proposta ADD COLUMN desfazer TEXT',
          );
        }
        // versão 7: resumos da conversa
        if (antiga < 7) await db.execute(criarResumo);
        // versão 8: áudios guardados e suporte
        if (antiga < 8) {
          await db.execute(criarMensagemAudio);
          await db.execute(criarMensagemSuporte);
        }
        // versão 9: quantidade personalizada na refeição
        if (antiga < 9) {
          await db.execute(
            'ALTER TABLE refeicao_alimento ADD COLUMN quantidade REAL',
          );
        }
        // versão 10: guia do primeiro acesso
        if (antiga < 10) await db.execute(criarPreferencia);
      },
    ),
  );
}
