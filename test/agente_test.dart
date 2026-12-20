import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:monstro_na_dieta/core/client/auth_interceptor.dart';
import 'package:monstro_na_dieta/core/client/rest_client.dart';
import 'package:monstro_na_dieta/core/error/exceptions.dart';
import 'package:monstro_na_dieta/core/error/failures.dart';
import 'package:monstro_na_dieta/core/injection/injection.dart';
import 'package:monstro_na_dieta/core/log/app_logger.dart';
import 'package:monstro_na_dieta/core/ui/l10n/l10n.dart';
import 'package:monstro_na_dieta/features/assistente/data/datasource/remote/gemini_remote_datasource_impl.dart';
import 'package:monstro_na_dieta/features/assistente/data/repository/modelo_gemini.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/diario_alteracoes.dart';
import 'package:monstro_na_dieta/features/assistente/domain/usecase/ferramentas/catalogo_de_ferramentas.dart';
import 'package:monstro_na_dieta/features/assistente/domain/entity/acao_proposta.dart';
import 'package:monstro_na_dieta/features/assistente/domain/usecase/agente.dart';
import 'package:monstro_na_dieta/features/assistente/domain/usecase/ferramenta.dart';
import 'package:monstro_na_dieta/features/assistente/domain/entity/mensagem_chat.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/modelo_ia.dart';
import 'package:monstro_na_dieta/features/assistente/domain/usecase/prompts.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'apoio.dart';
import 'modelo_falso.dart';

void main() {
  late Database db;
  late App app;
  late ModeloFalso modelo;

  setUp(() async {
    modelo = ModeloFalso();
    (db, app) = await abrirApp(modelo: modelo);
  });
  tearDown(() => db.close());

  /// Resultado que o agente devolveu ao modelo para a chamada [i].
  Map<String, Object?> resultado([int i = 0]) {
    final passos = modelo.entradas.last
        .where((p) => p['type'] == 'function_result')
        .toList();
    final texto =
        ((passos[i]['result'] as List).first as Map)['text'] as String;
    return {...jsonDecode(texto) as Map, 'is_error': passos[i]['is_error']};
  }

  Ferramenta ferramenta(String nome) =>
      app.agente.ferramentas.firstWhere((f) => f.nome == nome);

  test('toda ferramenta tem declaração válida', () {
    expect(app.agente.ferramentas.length, 21);
    for (final f in app.agente.ferramentas) {
      expect(f.nome, matches(RegExp(r'^[a-z_]+$')));
      expect(f.descricao, isNotEmpty);
      expect(() => jsonEncode(f.declaracao), returnsNormally);
      expect(f.parametros.keys, containsAll(f.obrigatorios));
    }
  });

  test('consultas leem o banco sem expor nome nem e-mail', () async {
    await app.auth.entrar('segredo@exemplo.com', '1234');
    for (final f in app.agente.ferramentas.whereType<FerramentaConsulta>()) {
      if (f.nome == 'medir_em_colheres') continue;
      final json = jsonEncode(await f.consultar(const {}));
      expect(json, isNot(contains('Gustavo')), reason: f.nome);
      expect(json, isNot(contains('segredo@')), reason: f.nome);
    }
    final medir = ferramenta('medir_em_colheres') as FerramentaConsulta;
    final r = await medir.consultar({
      'alimento': 'arroz',
      'refeicao': 'almoço',
    });
    expect(jsonEncode(r), contains('"Colher de sopa":"20"'));
  });

  test('escrita só acontece depois de aplicar', () async {
    modelo.roteiro([
      ('registrar_treino_calorias', {'kcal': 500}),
    ], 'Preparei, confirma aí.');
    await app.assistente.enviar('Treinei e gastei 500 kcal');
    final acao = app.assistente.mensagens.last.acao!;
    expect(acao.titulo, 'Registrar treino');
    expect(resultado()['situacao'], Prompts.aguardandoConfirmacao);

    await app.refeicoes.carregar();
    expect(app.refeicoes.kcalTreinoHoje, 0);

    await app.assistente.responderAcao(acao, StatusAcao.aplicada);
    expect(app.refeicoes.kcalTreinoHoje, 500);
    expect(app.assistente.mensagens.last.acao?.status, StatusAcao.aplicada);
    expect(app.assistente.consumirAlteracao(), isTrue);
  });

  test(
    'troca de alimento aplicada muda a refeição; cancelar não muda',
    () async {
      const args = {
        'refeicao': 'Almoço',
        'remover': 'arroz',
        'adicionar': 'macarrão',
      };
      List<String> almoco() => [
        for (final i
            in app.refeicoes.plano[app.refeicoes.refeicoes
                .firstWhere((r) => r.nome == 'Almoço')
                .id]!)
          i.descricao,
      ];

      modelo.roteiro([('trocar_alimento', args)], 'Confirma?');
      await app.assistente.enviar('troca o arroz');
      await app.assistente.responderAcao(
        app.assistente.mensagens.last.acao!,
        StatusAcao.cancelada,
      );
      expect(almoco(), contains('Arroz Branco Cozido'));

      modelo.roteiro([('trocar_alimento', args)], 'Confirma?');
      await app.assistente.enviar('troca o arroz');
      await app.assistente.responderAcao(
        app.assistente.mensagens.last.acao!,
        StatusAcao.aplicada,
      );
      expect(almoco(), contains('Macarrão Cozido'));
      expect(almoco(), isNot(contains('Arroz Branco Cozido')));
    },
  );

  test('argumentos inválidos voltam como erro e não criam proposta', () async {
    modelo.roteiro([
      ('atualizar_peso', {'peso_kg': 5}),
      ('excluir_refeicao', {'refeicao': 'brunch'}),
      ('ferramenta_inventada', {}),
    ], 'Não deu.');
    await app.assistente.enviar('faz aí');
    expect(app.assistente.mensagens.last.acao, isNull);
    expect(resultado(0)['erro'], contains('entre 30 e 300'));
    expect(resultado(1)['erro'], contains('Café da manhã'));
    expect(resultado(2)['is_error'], isTrue);
  });

  test('proposta que ficou inválida é marcada como não aplicada', () async {
    modelo.roteiro([
      ('concluir_refeicao', {'refeicao': 'Lanche'}),
    ], 'Confirma?');
    await app.assistente.enviar('comi o lanche');
    final acao = app.assistente.mensagens.last.acao!;
    // o usuário concluiu pela tela antes de tocar em Aplicar
    await app.refeicoes.concluir(
      app.refeicoes.refeicoes.firstWhere((r) => r.nome == 'Lanche'),
    );
    await app.assistente.responderAcao(acao, StatusAcao.aplicada);
    final comAcao = app.assistente.mensagens.lastWhere((m) => m.acao != null);
    expect(comAcao.acao!.status, StatusAcao.falhou);
    expect(
      app.assistente.mensagens.last.conteudo,
      contains('já está concluída'),
    );
  });

  test(
    'várias mudanças vão em um cartão, aplicam juntas e voltam atrás',
    () async {
      modelo.roteiro([
        (
          'criar_refeicao',
          {
            'nome': 'Ceia',
            'percentual': 10,
            'alimentos': ['aveia'],
          },
        ),
        (
          'cadastrar_alimento',
          {
            'nome': 'Tapioca', 'quantidade_referencia': 100, 'unidade': 'g', //
            'kcal': 240, 'proteina_g': 0, 'carbo_g': 60, 'gordura_g': 0,
          },
        ),
        ('atualizar_meta', {'objetivo': 'massa'}),
        ('atualizar_peso', {'peso_kg': 80}),
        (
          'adicionar_exercicio',
          {'exercicio': 'Flexão', 'repeticao': '3 x 30s', 'treino': 'C'},
        ),
        ('marcar_exercicio', {'exercicio': 'Peck deck', 'concluido': true}),
      ], 'Confirma aí.');
      await app.assistente.enviar('várias coisas');
      final acao = app.assistente.mensagens.last.acao!;
      expect(acao.tipo, 'lote');
      expect(acao.titulo, '6 mudanças');
      expect(acao.itens, hasLength(6));
      Future<List<String>> retrato() async => [
        for (final tabela in [
          'refeicao', 'refeicao_alimento', 'alimento', 'meta_dieta', //
          'avaliacao', 'exercicio', 'exercicio_concluido', 'treino', 'dia',
        ])
          '$tabela: ${await db.query(tabela, orderBy: 'rowid')}',
      ];
      final antes = await retrato();
      await app.assistente.responderAcao(acao, StatusAcao.aplicada);
      expect(app.refeicoes.refeicoes.map((r) => r.nome), contains('Ceia'));
      expect(app.alimentos.ativos.map((a) => a.nome), contains('Tapioca'));
      expect(app.dieta.meta.objetivo.name, 'massa');
      expect(app.dieta.avaliacao.pesoKg, 80);
      expect(app.dieta.meta.proteinaG, 160);
      expect(app.treino.exercicios.map((e) => e.nome), contains('Flexão'));
      expect(app.treino.diasComTreino, isNotEmpty);

      // voltar atrás devolve o banco exatamente como estava
      final aplicada = app.assistente.mensagens
          .lastWhere((m) => m.acao != null)
          .acao!;
      expect(app.assistente.podeDesfazer(aplicada), isTrue);
      await app.assistente.desfazerAcao(aplicada);
      expect(await retrato(), antes);
      expect(
        app.refeicoes.refeicoes.map((r) => r.nome),
        isNot(contains('Ceia')),
      );
      expect(app.dieta.avaliacao.pesoKg, 62);
      expect(app.assistente.mensagens.last.conteudo, textos.tonhaoDesfeito);
      final desfeita = app.assistente.mensagens
          .lastWhere((m) => m.acao != null)
          .acao!;
      expect(desfeita.status, StatusAcao.desfeita);
      expect(app.assistente.podeDesfazer(desfeita), isFalse);
    },
  );

  test('se uma mudança do cartão falha, nenhuma fica', () async {
    modelo.roteiro([
      ('registrar_treino_calorias', {'kcal': 500}),
      ('concluir_refeicao', {'refeicao': 'Lanche'}),
    ], 'Confirma?');
    await app.assistente.enviar('treinei e comi o lanche');
    final acao = app.assistente.mensagens.last.acao!;
    await app.refeicoes.concluir(
      app.refeicoes.refeicoes.firstWhere((r) => r.nome == 'Lanche'),
    );
    await app.assistente.responderAcao(acao, StatusAcao.aplicada);
    await app.refeicoes.carregar();
    expect(app.refeicoes.kcalTreinoHoje, 0);
  });

  test('só a aplicação mais recente pode ser desfeita', () async {
    for (final kcal in [300, 400]) {
      modelo.roteiro([
        ('registrar_treino_calorias', {'kcal': kcal}),
      ], 'Confirma?');
      await app.assistente.enviar('treinei');
      await app.assistente.responderAcao(
        app.assistente.mensagens.last.acao!,
        StatusAcao.aplicada,
      );
    }
    final acoes = [
      for (final m in app.assistente.mensagens)
        if (m.acao != null) m.acao!,
    ];
    expect(app.assistente.podeDesfazer(acoes.first), isFalse);
    await app.assistente.desfazerAcao(acoes.last);
    expect(app.refeicoes.kcalTreinoHoje, 300);
  });

  test('o histórico vai ao modelo com a situação das propostas', () async {
    modelo.roteiro([
      ('registrar_treino_calorias', {'kcal': 300}),
    ], 'Confirma?');
    await app.assistente.enviar('treinei 300');
    await app.assistente.responderAcao(
      app.assistente.mensagens.last.acao!,
      StatusAcao.cancelada,
    );
    await app.assistente.enviar('e agora?');
    final contexto = jsonEncode(modelo.entradas.last);
    expect(modelo.entradas.last.first['type'], 'user_input');
    expect(modelo.instrucoes.last, contains(': cancelada'));
    expect(contexto, isNot(contains('[Proposta')));
  });

  test(
    'anotação interna copiada pelo modelo não aparece na conversa',
    () async {
      modelo.roteiro(
        [],
        'Li a tabela.\n[Proposta: Cadastrar Pão. Situação: x]',
      );
      modelo.respostas.removeAt(0);
      await app.assistente.enviar('leia');
      expect(app.assistente.mensagens.last.conteudo, 'Li a tabela.');
    },
  );

  test(
    'várias fotos vão juntas, ficam salvas e o contexto tem limite',
    () async {
      Uint8List jpeg(int n) => Uint8List.fromList([0xFF, 0xD8, 0xFF, n]);
      int imagens() =>
          RegExp('"type":"image"')
              .allMatches(jsonEncode(modelo.entradas.last))
              .length;

      await app.assistente.enviar('', fotos: [jpeg(1), jpeg(2), jpeg(3)]);
      final enviada = app.assistente.mensagens.firstWhere(
        (m) => m.fotos.isNotEmpty,
      );
      expect(enviada.tipo, TipoMensagem.foto);
      expect(enviada.fotos, [jpeg(1), jpeg(2), jpeg(3)]);
      final conteudo = modelo.entradas.last.last['content'] as List;
      expect(conteudo, hasLength(4)); // texto e três imagens
      expect((conteudo[0] as Map)['text'], Prompts.fotoSemLegenda);
      expect((conteudo[1] as Map)['mime_type'], 'image/jpeg');
      expect((conteudo[3] as Map)['data'], base64Encode(jpeg(3)));

      await app.assistente.enviar('estas', fotos: List.generate(5, jpeg));
      expect(imagens(), 8);
      await app.assistente.enviar('mais uma', fotos: [jpeg(9)]);
      expect(imagens(), 6); // as três primeiras saem para caber no limite
      expect(jsonEncode(modelo.entradas.last), contains(Prompts.fotoAntiga));
    },
  );

  test('só 6 mensagens vão na íntegra; o resto vira até 3 resumos', () async {
    for (var i = 1; i <= 14; i++) {
      await app.assistente.enviar('pergunta $i');
      expect(modelo.entradas.last.length, lessThanOrEqualTo(6));
      expect(modelo.entradas.last.first['type'], 'user_input');
      expect(jsonEncode(modelo.entradas.last.last), contains('pergunta $i'));
    }
    expect(modelo.resumidos.length, greaterThan(3));
    final guardados = await db.query('resumo_conversa', orderBy: 'id');
    expect(guardados, hasLength(3));
    // os três últimos resumos, gravados por cima dos antigos
    final total = modelo.resumidos.length;
    expect(
      {for (final r in guardados) r['texto']},
      {for (var n = total - 2; n <= total; n++) 'R$n'},
    );
    expect(guardados.map((r) => r['id']), [1, 2, 3]);
    expect(modelo.instrucoes.last, contains('- R$total'));
    expect(modelo.instrucoes.last, isNot(contains('- R1\n')));
  });

  test('sem chave, o Tonhão explica o que falta', () async {
    await db.close();
    (db, app) = await abrirApp(
      modelo: ModeloGemini(
        RemotoSimulado((_, _) async => '{}'),
        loggerMudo(),
        chave: '',
      ),
    );
    await app.assistente.enviar('oi');
    expect(app.assistente.mensagens.last.conteudo, textos.tonhaoSemChave);
  });

  group('Gemini (datasource simulado)', () {
    test('envia o formato da Interactions API e lê a resposta', () async {
      final remoto = RemotoSimulado(
        (corpo, chave) async => jsonEncode({
          'status': 'requires_action',
          'steps': [
            {'type': 'thought', 'signature': 's'},
            {
              'type': 'function_call',
              'id': 'f1',
              'name': 'consultar_dia',
              'arguments': {},
            },
          ],
        }),
      );
      final gemini = ModeloGemini(
        remoto,
        loggerMudo(),
        chave: 'abc',
        modelo: 'gemini-x',
      );
      final r = await gemini.gerar(
        instrucao: 'sistema',
        entrada: [gemini.passoUsuario('oi')],
        ferramentas: [ferramenta('consultar_dia').declaracao],
      );
      final corpo = remoto.corpos.single;
      expect(remoto.chaves.single, 'abc');
      expect(corpo['model'], 'gemini-x');
      expect(corpo['store'], isFalse);
      expect(corpo['system_instruction'], 'sistema');
      expect((corpo['tools'] as List).first['type'], 'function');
      expect((corpo['input'] as List).first['type'], 'user_input');
      expect(r.chamadas.single.nome, 'consultar_dia');
      expect(r.passos.first['signature'], 's');
      expect(
        gemini.passoResultado(r.chamadas.single, {'a': 1})['call_id'],
        'f1',
      );
    });

    test('RestClient manda a chave no cabeçalho e o JSON no corpo', () async {
      late http.Request pedido;
      final cliente = RestClientImpl(
        MockClient((r) async {
          pedido = r;
          return http.Response('{}', 200);
        }),
        AuthInterceptor(),
        getIt<AppLogger>(),
      );
      await GeminiRemoteDataSourceImpl(cliente)
          .gerar({'model': 'm'}, chave: 'abc');
      expect(pedido.url.path, '/v1beta/interactions');
      expect(pedido.url.query, isEmpty);
      expect(pedido.headers['x-goog-api-key'], 'abc');
      expect(pedido.headers.containsKey('Api-Revision'), isFalse);
      expect((jsonDecode(pedido.body) as Map)['model'], 'm');
    });

    test(
      'modelo lotado: recomeça no reserva; chave errada não insiste',
      () async {
        Future<(List<String>, Object)> perguntar(
          int Function(String) status,
        ) async {
          final tentados = <String>[];
          final remoto = RemotoSimulado((corpo, chave) async {
            final nome = corpo['model'] as String;
            tentados.add(nome);
            final codigo = status(nome);
            if (codigo >= 400) {
              throw ServerException('{}', statusCode: codigo);
            }
            return jsonEncode({
              'steps': [
                {
                  'type': 'model_output',
                  'content': [
                    {'type': 'text', 'text': 'oi do $nome'},
                  ],
                },
              ],
            });
          });
          final gemini = ModeloGemini(
            remoto,
            loggerMudo(),
            chave: 'abc',
            modelo: 'principal',
            reservas: ['reserva'],
          );
          try {
            final r =
                await Agente(
                  gemini,
                  getIt<CatalogoDeFerramentas>(),
                  getIt<DiarioAlteracoes>(),
                ).conversar(
                  app.assistente.mensagens,
                  idioma: 'pt',
                  hoje: '2026-01-01',
                );
            return (tentados, r.texto);
          } on ErroIa catch (e) {
            return (tentados, e.failure.code);
          }
        }

        var (tentados, texto) = await perguntar(
          (m) => m == 'principal' ? 503 : 200,
        );
        expect(tentados, ['principal', 'reserva']);
        expect(texto, 'oi do reserva');
        (tentados, texto) = await perguntar((_) => 503);
        expect(texto, FailureCode.iaSobrecarregado);
        (tentados, texto) = await perguntar((_) => 401);
        expect(tentados, ['principal']);
        expect(texto, FailureCode.iaChaveInvalida);
      },
    );

    test('traduz os erros em códigos', () async {
      Future<FailureCode?> erro(int status, String corpo) async {
        final gemini = ModeloGemini(
          RemotoSimulado((_, _) async {
            if (status >= 400) throw ServerException(corpo, statusCode: status);
            return corpo;
          }),
          loggerMudo(),
          chave: 'abc',
        );
        try {
          await gemini.gerar(instrucao: '', entrada: [], ferramentas: []);
          return null;
        } on ErroIa catch (e) {
          return e.failure.code;
        }
      }

      expect(
        await erro(400, '[{"error":{"message":"API key not valid."}}]'),
        FailureCode.iaChaveInvalida,
      );
      expect(await erro(429, '{}'), FailureCode.iaLimiteExcedido);
      expect(await erro(500, '{}'), FailureCode.serverStatus);
      expect(await erro(200, 'isto não é json'), FailureCode.iaFalhaDoServico);
    });
  });
}
