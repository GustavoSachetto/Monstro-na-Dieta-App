import 'package:monstro_na_dieta/core/di/injector.dart';
import 'package:monstro_na_dieta/core/storage/app_database.dart';
import 'package:monstro_na_dieta/features/assistente/domain/audio.dart';
import 'package:monstro_na_dieta/features/assistente/domain/modelo_ia.dart';
import 'package:monstro_na_dieta/features/notificacoes/domain/lembretes.dart';
import 'package:monstro_na_dieta/features/abertura/domain/condicoes_aparelho.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'audio_falso.dart';
import 'modelo_falso.dart';

/// App completo sobre um SQLite em memória, com os dados de exemplo e um
/// modelo de IA de mentira (os testes não chamam o Gemini).
Future<(Database, Injector)> abrirApp({
  ModeloIa? modelo,
  Gravador? gravador,
  Tocador? tocador,
}) async {
  sqfliteFfiInit();
  final db = await abrirBanco(databaseFactoryFfi, inMemoryDatabasePath);
  final injector = Injector(
    db,
    modelo: modelo ?? ModeloFalso(),
    gravador: gravador ?? GravadorFalso(),
    tocador: tocador ?? TocadorFalso(),
    notificador: NotificadorMudo(),
    verificador: AparelhoBom(),
  );
  // as telas são testadas sem o guia do primeiro acesso por cima
  await injector.tutorial.encerrar();
  await injector.carregar();
  return (db, injector);
}

class NotificadorMudo implements Notificador {
  @override
  Future<void> agendar(List<Lembrete> lembretes) async {}

  @override
  Future<void> cancelar() async {}
}

class AparelhoBom implements VerificadorAparelho {
  @override
  Future<CondicoesAparelho> verificar() async =>
      const CondicoesAparelho(temInternet: true);

  @override
  Future<bool> temInternet() async => true;

  @override
  Stream<void> get mudancasDeRede => const Stream.empty();
}
