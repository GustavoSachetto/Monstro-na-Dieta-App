import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:monstro_na_dieta/core/client/auth_interceptor.dart';
import 'package:monstro_na_dieta/core/client/rest_client.dart';
import 'package:monstro_na_dieta/core/log/entity/nivel_log.dart';
import 'package:monstro_na_dieta/features/assistente/data/datasource/remote/gemini_remote_datasource_impl.dart';
import 'package:monstro_na_dieta/features/assistente/data/repository/modelo_gemini.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/modelo_ia.dart';
import 'package:monstro_na_dieta/core/injection/injection.dart';
import 'package:monstro_na_dieta/core/log/app_logger.dart';
import 'package:monstro_na_dieta/core/log/entity/log_repository.dart';
import 'package:monstro_na_dieta/core/log/entity/requisicao_log.dart';

import 'apoio.dart';

void main() {
  test('grava sucesso e erro e monta o lote só com erros', () async {
    final (db, _) = await abrirApp();
    final logger = getIt<AppLogger>();
    await logger.sucesso('pagamento', 'confirmado', atributos: {'tela': 'A'});
    await logger.erro(
      'pagamento',
      'tempo_esgotado_confirmacao_pagamento',
      erro: StateError('x'),
      atributos: {'tentativa': 2, 'latencia_ms': 8012},
      requisicao: RequisicaoLog(
        metodo: 'POST',
        endpoint: '/v1/pagamentos/confirmar',
        iniciadaEm: DateTime.utc(2026, 12, 20, 17, 19, 34, 108),
        concluidaEm: DateTime.utc(2026, 12, 20, 17, 19, 42, 120),
        tentativa: 2,
      ),
    );
    final repo = getIt<LogRepository>();
    final todos = await repo.eventos();
    expect(todos.where((e) => e.categoria == 'pagamento'), hasLength(2));
    expect(todos.any((e) => e.categoria == 'tutorial'), isTrue);
    final lotes = await repo.montarLotes();
    expect(lotes, hasLength(1));
    final json = jsonDecode(jsonEncode(lotes.single.toJson())) as Map;
    expect(json.keys, [
      'id_lote',
      'enviado_em',
      'id_sessao',
      'origem',
      'eventos',
    ]);
    final eventos = json['eventos'] as List;
    expect(eventos, hasLength(1));
    expect(eventos.single['nivel'], 'erro');
    expect(eventos.single['erro'], {'tipo': 'StateError', 'tratado': true});
    expect(eventos.single['requisicao'], {
      'metodo': 'POST',
      'endpoint': '/v1/pagamentos/confirmar',
      'iniciada_em': '2026-12-20T17:19:34.108Z',
      'concluida_em': '2026-12-20T17:19:42.120Z',
      'duracao_ms': 8012,
      'tentativa': 2,
    });
    expect(
      json['origem'].keys,
      containsAll([
        'tipo',
        'plataforma',
        'versao',
        'compilacao',
        'ambiente',
        'dispositivo',
        'rede',
      ]),
    );
    expect(json['origem'].containsKey('servico'), isFalse);
    await repo.marcarEnviados([
      for (final e in eventos) e['id_evento'] as String,
    ]);
    expect(await repo.montarLotes(), isEmpty);
    await db.close();
  });

  test('resposta 200 com JSON inválido grava erro com a requisição', () async {
    final (db, _) = await abrirApp();
    final log = getIt<AppLogger>();
    final gemini = ModeloGemini(
      GeminiRemoteDataSourceImpl(
        RestClientImpl(
          MockClient((_) async => http.Response('isto não é json', 200)),
          AuthInterceptor(),
          log,
        ),
      ),
      log,
      chave: 'abc',
    );
    await expectLater(
      gemini.gerar(instrucao: '', entrada: [], ferramentas: []),
      throwsA(isA<ErroIa>()),
    );
    final eventos = await getIt<LogRepository>().eventos();
    final sucesso = eventos.firstWhere(
      (e) => e.mensagem == 'requisicao_concluida',
    );
    final invalida = eventos.firstWhere(
      (e) => e.mensagem == 'resposta_invalida',
    );
    expect(sucesso.nivel, NivelLog.sucesso);
    expect(invalida.nivel, NivelLog.erro);
    expect(invalida.requisicao, isNotNull);
    expect(invalida.requisicao!.endpoint, '/v1beta/interactions');
    expect(invalida.atributos['codigo'], 'iaFalhaDoServico');
    expect(invalida.erro!.tipo, 'ErroIa');
    await db.close();
  });
}
