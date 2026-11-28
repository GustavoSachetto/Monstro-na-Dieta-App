import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Dados do app vindos do `.env`.
abstract final class AppConfig {
  /// Vazio quando não configurada: aí a versão não aparece.
  static String get versao =>
      dotenv.isInitialized ? (dotenv.maybeGet('APP_VERSION') ?? '').trim() : '';
}
