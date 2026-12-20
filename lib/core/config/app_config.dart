import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../ui/l10n/l10n.dart';

/// Desenvolvimento, homologação, demonstração ou produção.
enum Ambiente { dev, hml, demo, prd }

/// Dados do app vindos do `.env`.
abstract final class AppConfig {
  static String _env(String nome) =>
      dotenv.isInitialized ? (dotenv.maybeGet(nome) ?? '').trim() : '';

  /// Texto no idioma em uso (`NOME_EN`), com o português como reserva.
  static String _traduzido(String nome) {
    if (textos.localeName == 'pt') return _env(nome);
    final traduzido = _env('${nome}_${textos.localeName.toUpperCase()}');
    return traduzido.isEmpty ? _env(nome) : traduzido;
  }

  /// Vazio quando não configurada: aí a versão não aparece.
  static String get versao => _env('APP_VERSION');

  /// O que o app faz, mostrado ao tocar na versão. Quebras de linha: `\n`.
  static String get descricao => _traduzido('APP_DESCRICAO');

  /// Texto dos termos de uso; vazio dispensa o aceite no cadastro.
  static String get termos => _traduzido('TERMOS_DE_USO');

  /// `AMBIENTE` no `.env`; sem valor reconhecido, é produção.
  static Ambiente get ambiente =>
      Ambiente.values.asNameMap()[_env('AMBIENTE').toLowerCase()] ??
      Ambiente.prd;
}
