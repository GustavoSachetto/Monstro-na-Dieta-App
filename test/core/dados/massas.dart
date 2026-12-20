import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:monstro_na_dieta/core/consts/app_consts.dart';
import 'package:monstro_na_dieta/core/database/schema.dart';
import 'package:monstro_na_dieta/core/database/seed.dart';
import 'package:monstro_na_dieta/core/injection/injection.dart';
import 'package:monstro_na_dieta/core/utils/datas.dart';
import 'package:monstro_na_dieta/features/alimentos/domain/entity/alimento.dart';
import 'package:monstro_na_dieta/features/alimentos/domain/repository/alimento_repository.dart';
import 'package:monstro_na_dieta/features/assistente/domain/entity/mensagem_chat.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/assistente_repository.dart';
import 'package:monstro_na_dieta/features/auth/domain/repository/auth_repository.dart';
import 'package:monstro_na_dieta/features/refeicoes/domain/repository/refeicao_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Massas de dados dos testes. Tudo entra pelos repositórios do app, do mesmo
/// jeito que o app grava, e nunca pela tela: os testes só cuidam de abrir
/// telas e conferir o que aparece.
class Massas {
  Massas._();

  /// Imagem PNG de 1 pixel, válida para a tela desenhar.
  static final List<int> fotoMinima = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  /// Usuário que já fez login com e-mail e senha.
  static Future<void> usuarioLogado({
    String email = 'eu@exemplo.com',
    String senha = '1234',
  }) async {
    await getIt<AuthRepository>().entrarComSenha(email, senha);
  }

  /// Treino do dia já registrado, com as calorias gastas.
  static Future<void> treinoDeHoje({required int kcal}) async {
    await getIt<RefeicaoRepository>().salvarKcalTreino(chaveHoje(), kcal);
  }

  /// Alimento novo no cadastro do usuário.
  static Future<void> alimento({
    required String nome,
    double kcal = 100,
    double proteina = 0,
    double carbo = 0,
    double gordura = 0,
  }) async {
    await getIt<AlimentoRepository>().salvar(
      Alimento(
        usuarioId: usuarioLocal,
        nome: nome,
        qtdReferencia: 100,
        unidade: Unidade.g,
        carbo: carbo,
        gordura: gordura,
        proteina: proteina,
        kcal: kcal,
      ),
    );
  }

  /// Conversa antiga com o Tonhão: [pares] perguntas e respostas.
  static Future<void> conversaComOTonhao({required int pares}) async {
    final repositorio = getIt<AssistenteRepository>();
    final base = DateTime.now().subtract(Duration(minutes: pares * 2 + 5));
    for (var i = 1; i <= pares; i++) {
      await repositorio.adicionar(
        MensagemChat(
          usuarioId: usuarioLocal,
          autor: Autor.usuario,
          conteudo: 'pergunta antiga $i',
          criadoEm: base.add(Duration(minutes: i * 2)),
        ),
      );
      await repositorio.adicionar(
        MensagemChat(
          usuarioId: usuarioLocal,
          autor: Autor.assistente,
          conteudo: 'resposta antiga $i',
          criadoEm: base.add(Duration(minutes: i * 2 + 1)),
        ),
      );
    }
  }

  /// Arquivo de banco no formato de uma versão antiga do app.
  ///
  /// A versão 3 não tinha fotos nem áudios nas mensagens; a 4 guardava uma
  /// única foto na própria mensagem. O arquivo fica em [pasta].
  static Future<String> bancoAntigo(
    Directory pasta, {
    required int versao,
    List<int>? foto,
  }) async {
    sqfliteFfiInit();
    final caminho = '${pasta.path}${Platform.pathSeparator}antigo.db';
    const novidades = [
      criarMensagemFoto,
      criarResumo,
      criarMensagemAudio,
      criarMensagemSuporte,
      criarPreferencia,
      criarLogEvento,
    ];
    final db = await databaseFactoryFfi.openDatabase(
      caminho,
      options: OpenDatabaseOptions(
        version: versao,
        onCreate: (db, _) async {
          for (final sql in criarTabelas) {
            if (novidades.contains(sql)) continue;
            final antigo = sql.replaceAll(', desfazer TEXT)', ')');
            await db.execute(
              versao == 4 && sql.contains('CREATE TABLE mensagem_chat')
                  ? antigo.replaceAll('NOT NULL)', 'NOT NULL, foto BLOB)')
                  : antigo,
            );
          }
          await semear(db);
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
    return caminho;
  }
}
