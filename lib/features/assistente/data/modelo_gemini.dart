import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../core/config/ia_config.dart';
import '../domain/audio.dart';
import '../domain/modelo_ia.dart';
import '../domain/prompts.dart';
import '../../../core/l10n/l10n.dart';

/// Gemini pela Interactions API (REST). Usa `store: false`: o Google não
/// guarda a conversa para consulta; o histórico vai inteiro a cada chamada.
///
/// Não envie o cabeçalho `Api-Revision`: ele quebra o CORS na web.
class ModeloGemini implements ModeloIa {
  ModeloGemini({
    http.Client? cliente,
    String? chave,
    String? modelo,
    List<String> reservas = IaConfig.reservas,
  }) : _cliente = cliente ?? http.Client(),
       chave = chave ?? IaConfig.chave,
       _modelos = {modelo ?? IaConfig.modelo, ...reservas}.toList();

  final http.Client _cliente;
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
    final http.Response resposta;
    try {
      resposta = await _cliente
          .post(
            Uri.parse(IaConfig.endpoint),
            headers: {
              'x-goog-api-key': chave,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': modelo,
              'system_instruction': instrucao,
              'input': entrada,
              if (ferramentas.isNotEmpty) 'tools': ferramentas,
              'generation_config': {'thinking_level': IaConfig.raciocinio},
              'store': false,
            }),
          )
          .timeout(IaConfig.tempoLimite);
    } on TimeoutException {
      throw ErroIa(Prompts.semConexao);
    } on http.ClientException {
      throw ErroIa(Prompts.semConexao);
    }

    final corpo = utf8.decode(resposta.bodyBytes, allowMalformed: true);
    final status = resposta.statusCode;
    if (status != 200) {
      throw ErroIa(
        _mensagemDeErro(status, corpo),
        // modelo inexistente, limite do modelo ou serviço fora
        indisponivel: const {404, 429, 500, 503, 504}.contains(status),
      );
    }
    return interpretar(corpo);
  }

  static String _mensagemDeErro(int status, String corpo) {
    // chave inválida chega como 400, 401 ou 403
    final chaveRecusada =
        status == 401 ||
        status == 403 ||
        corpo.contains('API_KEY_INVALID') ||
        corpo.contains('API key not valid') ||
        corpo.contains('"authentication"');
    if (chaveRecusada) return Prompts.chaveInvalida;
    if (status == 429) return Prompts.limiteExcedido;
    if (status == 503) return Prompts.sobrecarregado;
    return textos.tonhaoErroStatus(Prompts.falhaDoServico, status);
  }

  static RespostaModelo interpretar(String corpo) {
    try {
      final json = jsonDecode(corpo) as Map<String, Object?>;
      if (json['status'] == 'failed') {
        throw ErroIa(Prompts.falhaDoServico);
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
      throw ErroIa(Prompts.falhaDoServico);
    }
  }
}
