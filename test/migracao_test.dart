import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:monstro_na_dieta/core/database/app_database.dart';
import 'package:monstro_na_dieta/core/database/schema.dart';
import 'package:monstro_na_dieta/core/database/seed.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory pasta;
  late String caminho;

  setUp(() {
    sqfliteFfiInit();
    pasta = Directory.systemTemp.createTempSync('monstro');
    caminho = '${pasta.path}${Platform.pathSeparator}antigo.db';
  });
  tearDown(() => pasta.deleteSync(recursive: true));

  /// Banco como era na versão [versao] (3: sem foto; 4: uma foto na mensagem).
  Future<void> criarAntigo(int versao, {List<int>? foto}) async {
    final db = await databaseFactoryFfi.openDatabase(
      caminho,
      options: OpenDatabaseOptions(
        version: versao,
        onCreate: (db, _) async {
          for (final sql in criarTabelas) {
            if ([
              criarMensagemFoto,
              criarResumo,
              criarMensagemAudio,
              criarMensagemSuporte,
              criarPreferencia,
              criarLogEvento,
            ].contains(sql)) {
              continue;
            }
            final antigo = sql.replaceAll(', desfazer TEXT)', ')');
            await db.execute(
              versao == 4 && sql.contains('CREATE TABLE mensagem_chat')
                  ? antigo.replaceAll('NOT NULL)', 'NOT NULL, foto BLOB)')
                  : antigo,
            );
          }
          await semear(db);
          // o seed é o atual: a coluna nova sai depois, como no banco antigo
          await db.execute(
            'ALTER TABLE refeicao_alimento DROP COLUMN quantidade',
          );
          if (foto != null) {
            await db.update('mensagem_chat', {
              'foto': Uint8List.fromList(foto),
            });
          }
        },
      ),
    );
    await db.close();
  }

  test('banco da versão 3 chega à atual sem perder mensagens', () async {
    await criarAntigo(3);
    final novo = await abrirBanco(databaseFactoryFfi, caminho);
    expect(await novo.query('mensagem_chat'), hasLength(1));
    expect(await novo.query('mensagem_foto'), isEmpty);
    expect(await novo.query('resumo_conversa'), isEmpty);
    expect(await novo.query('mensagem_audio'), isEmpty);
    expect(await novo.query('mensagem_suporte'), isEmpty);
    final ligacao = await novo.rawQuery('PRAGMA table_info(refeicao_alimento)');
    expect(ligacao.map((c) => c['name']), contains('quantidade'));
    final colunas = await novo.rawQuery('PRAGMA table_info(acao_proposta)');
    expect(colunas.map((c) => c['name']), contains('desfazer'));
    await novo.close();
  });

  test('a foto única da versão 4 passa para a tabela de fotos', () async {
    await criarAntigo(4, foto: [1, 2, 3]);
    final novo = await abrirBanco(databaseFactoryFfi, caminho);
    final fotos = await novo.query('mensagem_foto');
    expect(fotos.single['dados'], [1, 2, 3]);
    await novo.close();
  });
}
