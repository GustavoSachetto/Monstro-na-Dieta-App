import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuração do Gemini. A chave vem do arquivo `.env`, carregado no
/// `main` (fica fora do Git).
///
/// Atenção: o `.env` vai dentro do app instalado e a chave pode ser extraída.
/// Antes de publicar, as chamadas devem passar por um servidor seu.
abstract final class IaConfig {
  static String _env(String nome) =>
      dotenv.isInitialized ? (dotenv.maybeGet(nome) ?? '').trim() : '';

  static String get chave => _env('GEMINI_API_KEY');

  static String get modelo {
    final nome = _env('GEMINI_MODEL');
    return nome.isEmpty ? 'gemini-3.6-flash' : nome;
  }

  /// Usados, nesta ordem, quando o principal está sobrecarregado.
  static const reservas = ['gemini-3.5-flash-lite', 'gemini-3.8-flash'];

  static const endpoint =
      'https://generativelanguage.googleapis.com/v1beta/interactions';

  /// low, medium ou high: quanto o modelo pensa antes de responder.
  static const raciocinio = 'low';

  static const tempoLimite = Duration(seconds: 60);

  /// Máximo de idas ao modelo numa mesma pergunta.
  static const maximoDeRodadas = 6;

  /// Fotos que podem ir numa mensagem.
  static const fotosPorMensagem = 5;

  /// Fotos anteriores e atuais que seguem ao modelo, no total.
  static const fotosNoContexto = 8;

  /// Quantas mensagens anteriores seguem junto como contexto.
  static const mensagensDeContexto = 20;
}
