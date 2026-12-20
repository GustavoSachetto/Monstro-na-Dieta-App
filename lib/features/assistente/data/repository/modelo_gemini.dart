import '../../../../core/log/app_logger.dart';
import '../../../../core/client/rest_client.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import '../../../../core/config/ia_config.dart';
import '../../../../core/consts/ia_consts.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entity/audio.dart';
import '../../domain/repository/modelo_ia.dart';
import '../datasource/remote/gemini_remote_datasource.dart';

/// Gemini pela Interactions API (REST). Usa `store: false`: o Google não
/// guarda a conversa para consulta; o histórico vai inteiro a cada chamada.
///
/// Não envie o cabeçalho `Api-Revision`: ele quebra o CORS na web.
@LazySingleton(as: ModeloIa, env: [Environment.prod])
class ModeloGemini implements ModeloIa {
  @factoryMethod
  ModeloGemini.padrao(GeminiRemoteDataSource remote, AppLogger log)
    : this(remote, log);

  ModeloGemini(
    this._remote,
    this._log, {
    String? chave,
    String? modelo,
    List<String> reservas = IaConfig.reservas,
  }) : chave = chave ?? IaConfig.chave,
       _modelos = {modelo ?? IaConfig.modelo, ...reservas}.toList();

  final GeminiRemoteDataSource _remote;
  final AppLogger _log;
  final String chave;
  final List<String> _modelos;
  var _atual = 0;

  String get modelo => _modelos[_atual];
  @override
  void usarPrincipal() => _atual = 0;

  @override
  bool usarReserva() {
    if (_atual >= _modelos.length - 1) return false;
    _atual++;
    return true;
  }

  @override
  bool get configurado => chave.isNotEmpty;

  static List<Passo> _texto(String texto) => [
    {'type': 'text', 'text': texto},
  ];

  @override
  Passo passoUsuario(
    String texto, {
    List<Uint8List> imagens = const [],
    List<AudioGravado> audios = const [],
  }) => {
    'type': 'user_input',
    'content': [
      ..._texto(texto),
      for (final audio in audios)
        {
          'type': 'audio',
          'mime_type': _tipoDoAudio(audio.mime),
          'data': base64Encode(audio.bytes),
        },
      for (final imagem in imagens)
        {
          'type': 'image',
          'mime_type': _tipoDe(imagem),
          'data': base64Encode(imagem),
        },
    ],
  };

  /// O celular grava AAC em MP4, que a API só aceita com o nome `audio/m4a`.
  static String _tipoDoAudio(String mime) =>
      mime == 'audio/mp4' ? 'audio/m4a' : mime;

  /// PNG, WebP ou, no caso comum das fotos, JPEG.
  static String _tipoDe(Uint8List b) {
    if (b.length > 3 && b[0] == 0x89 && b[1] == 0x50) return 'image/png';
    if (b.length > 11 && b[0] == 0x52 && b[8] == 0x57) return 'image/webp';
    return 'image/jpeg';
  }

  @override
  Passo passoAssistente(String texto) => {
    'type': 'model_output',
    'content': _texto(texto),
  };

  @override
  Passo passoResultado(
    ChamadaFerramenta chamada,
    Object? resultado, {
    bool erro = false,
  }) => {
    'type': 'function_result',
    'name': chamada.nome,
    'call_id': chamada.id,
    'result': _texto(jsonEncode(resultado)),
    if (erro) 'is_error': true,
  };

  @override
  Future<RespostaModelo> gerar({
    required String instrucao,
    required List<Passo> entrada,
    required List<Map<String, Object?>> ferramentas,
  }) async {
    final RestResponse resposta;
    try {
      resposta = await _remote.gerar(
        {
          'model': modelo,
          'system_instruction': instrucao,
          'input': entrada,
          if (ferramentas.isNotEmpty) 'tools': ferramentas,
          'generation_config': {'thinking_level': IaConsts.raciocinio},
          'store': false,
        },
        chave: chave,
        tentativa: _atual + 1,
      );
    } on NetworkException {
      throw const ErroIa(ValidationFailure(FailureCode.iaSemConexao));
    } on ServerException catch (e) {
      final status = e.statusCode ?? 0;
      throw ErroIa(
        _falhaDeStatus(status, e.message),
        indisponivel: const {404, 429, 500, 503, 504}.contains(status),
      );
    }
    try {
      return interpretar(resposta.body);
    } on ErroIa catch (erro) {
      await _log.erro(
        'rede',
        'resposta_invalida',
        erro: erro,
        requisicao: resposta.requisicao,
        atributos: {
          'status': resposta.statusCode,
          'codigo': erro.failure.code.name,
        },
      );
      rethrow;
    }
  }

  static Failure _falhaDeStatus(int status, String corpo) {
    final chaveRecusada =
        status == 401 ||
        status == 403 ||
        corpo.contains('API_KEY_INVALID') ||
        corpo.contains('API key not valid') ||
        corpo.contains('"authentication"');
    if (chaveRecusada) {
      return const ServerFailure(code: FailureCode.iaChaveInvalida);
    }
    if (status == 429) {
      return const ServerFailure(code: FailureCode.iaLimiteExcedido);
    }
    if (status == 503) {
      return const ServerFailure(code: FailureCode.iaSobrecarregado);
    }
    return ServerFailure(
      code: FailureCode.serverStatus,
      statusCode: status,
      args: [status],
    );
  }

  static RespostaModelo interpretar(String corpo) {
    try {
      final json = jsonDecode(corpo) as Map<String, Object?>;
      if (json['status'] == 'failed') {
        throw const ErroIa(ServerFailure(code: FailureCode.iaFalhaDoServico));
      }
      final passos = [
        for (final p in json['steps'] as List? ?? const [])
          (p as Map).cast<String, Object?>(),
      ];
      final texto = StringBuffer();
      final chamadas = <ChamadaFerramenta>[];
      for (final p in passos) {
        if (p['type'] == 'model_output') {
          for (final c in p['content'] as List? ?? const []) {
            if (c is Map && c['type'] == 'text') texto.write(c['text']);
          }
        } else if (p['type'] == 'function_call') {
          chamadas.add(
            ChamadaFerramenta(
              id: p['id'] as String,
              nome: p['name'] as String,
              argumentos:
                  (p['arguments'] as Map?)?.cast<String, Object?>() ?? const {},
            ),
          );
        }
      }
      return RespostaModelo(
        passos: passos,
        texto: texto.toString(),
        chamadas: chamadas,
      );
    } on ErroIa {
      rethrow;
    } catch (_) {
      throw const ErroIa(ServerFailure(code: FailureCode.iaFalhaDoServico));
    }
  }
}
