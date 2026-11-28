import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Desenvolvimento, homologação, dados de mentira ou produção.
enum Ambiente { dev, hml, mock, prd }

/// Dados do app vindos do `.env`.
abstract final class AppConfig {
  static String _env(String nome) =>
      dotenv.isInitialized ? (dotenv.maybeGet(nome) ?? '').trim() : '';

  /// Vazio quando não configurada: aí a versão não aparece.
  static String get versao => _env('APP_VERSION');

  /// O que o app faz, mostrado ao tocar na versão. Quebras de linha: `\n`.
  static String get descricao => _env('APP_DESCRICAO');

  /// Texto dos termos de uso; vazio dispensa o aceite no cadastro.
  static String get termos => _env('TERMOS_DE_USO');

  /// `AMBIENTE` no `.env`; sem valor reconhecido, é produção.
  static Ambiente get ambiente =>
      Ambiente.values.asNameMap()[_env('AMBIENTE').toLowerCase()] ??
      Ambiente.prd;
}
