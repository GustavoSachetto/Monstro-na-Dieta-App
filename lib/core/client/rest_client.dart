import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

import '../error/exceptions.dart';
import '../log/app_logger.dart';
import '../log/entity/requisicao_log.dart';
import 'auth_interceptor.dart';

class RestResponse {
  final int statusCode;
  final String body;
  final RequisicaoLog? requisicao;
  const RestResponse(this.statusCode, this.body, {this.requisicao});
}

abstract class RestClient {
  Future<RestResponse> get(
    String url, {
    Duration? timeout,
    int tentativa = 1,
    bool registrarLog = true,
  });

  Future<RestResponse> postJson(
    String url, {
    required Object body,
    Duration? timeout,
    String? apiKey,
    int tentativa = 1,
    bool registrarLog = true,
  });
}

@LazySingleton(as: RestClient)
class RestClientImpl implements RestClient {
  final http.Client _client;
  final AuthInterceptor _auth;
  final AppLogger _log;

  RestClientImpl(this._client, this._auth, this._log);

  @override
  Future<RestResponse> get(
    String url, {
    Duration? timeout,
    int tentativa = 1,
    bool registrarLog = true,
  }) => _enviar(
    'GET',
    url,
    () => _client.get(Uri.parse(url), headers: _auth.headersFor(url)),
    timeout,
    tentativa,
    registrarLog,
  );

  @override
  Future<RestResponse> postJson(
    String url, {
    required Object body,
    Duration? timeout,
    String? apiKey,
    int tentativa = 1,
    bool registrarLog = true,
  }) => _enviar(
    'POST',
    url,
    () => _client.post(
      Uri.parse(url),
      headers: {
        ..._auth.headersFor(url, apiKey: apiKey),
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    ),
    timeout,
    tentativa,
    registrarLog,
  );

  Future<RestResponse> _enviar(
    String metodo,
    String url,
    Future<http.Response> Function() pedido,
    Duration? limite,
    int tentativa,
    bool registrarLog,
  ) async {
    final iniciada = DateTime.now().toUtc();
    final endpoint = Uri.parse(url).path;
    Future<RequisicaoLog> registrar({int? status, Object? erro}) async {
      final requisicao = RequisicaoLog(
        metodo: metodo,
        endpoint: endpoint,
        iniciadaEm: iniciada,
        concluidaEm: DateTime.now().toUtc(),
        tentativa: tentativa,
      );
      if (!registrarLog) return requisicao;
      final atributos = {'status': ?status};
      if (erro == null) {
        await _log.sucesso(
          'rede',
          'requisicao_concluida',
          requisicao: requisicao,
          atributos: atributos,
        );
      } else {
        await _log.erro(
          'rede',
          'requisicao_falhou',
          erro: erro,
          requisicao: requisicao,
          atributos: atributos,
        );
      }
      return requisicao;
    }

    final http.Response resposta;
    try {
      resposta = limite == null
          ? await pedido()
          : await pedido().timeout(limite);
    } on TimeoutException catch (erro) {
      await registrar(erro: erro);
      throw const NetworkException();
    } on http.ClientException catch (erro) {
      await registrar(erro: erro);
      throw NetworkException(erro.message);
    }
    final corpo = utf8.decode(resposta.bodyBytes, allowMalformed: true);
    if (resposta.statusCode >= 400) {
      final erro = ServerException(corpo, statusCode: resposta.statusCode);
      await registrar(status: resposta.statusCode, erro: erro);
      throw erro;
    }
    final requisicao = await registrar(status: resposta.statusCode);
    return RestResponse(resposta.statusCode, corpo, requisicao: requisicao);
  }
}
