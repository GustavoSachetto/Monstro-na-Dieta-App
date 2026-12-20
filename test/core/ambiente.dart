import 'package:injectable/injectable.dart';
import 'package:monstro_na_dieta/core/database/app_database.dart';
import 'package:monstro_na_dieta/core/injection/carga_inicial.dart';
import 'package:monstro_na_dieta/core/injection/injection.dart';
import 'package:monstro_na_dieta/core/log/app_logger.dart';
import 'package:monstro_na_dieta/features/abertura/domain/repository/aparelho_repository.dart';
import 'package:monstro_na_dieta/features/abertura/presentation/bloc/conexao_bloc.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/gravador_repository.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/modelo_ia.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/tocador_repository.dart';
import 'package:monstro_na_dieta/features/notificacoes/domain/repository/notificador_repository.dart';
import 'package:monstro_na_dieta/features/tutorial/presentation/bloc/tutorial_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'fakes/aparelho_falso.dart';
import 'fakes/audio_falso.dart';
import 'fakes/modelo_falso.dart';

/// App montado só com dados locais: SQLite em memória e serviços de aparelho
/// e de IA trocados por fakes, sem nenhuma chamada externa.
class Ambiente {
  Ambiente._({
    required this.banco,
    required this.modelo,
    required this.gravador,
    required this.tocador,
  });

  final Database banco;
  final ModeloIa modelo;
  final GravadorFalso gravador;
  final TocadorFalso tocador;

  /// O modelo falso do Tonhão, para roteirizar as respostas da conversa.
  ModeloFalso get tonhao => modelo as ModeloFalso;

  /// Monta as dependências com um banco novo (ou o [banco] recebido).
  static Future<Ambiente> montar({
    ModeloIa? modelo,
    Database? banco,
    bool microfonePermitido = true,
  }) async {
    sqfliteFfiInit();
    await getIt.reset();
    final db =
        banco ?? await abrirBanco(databaseFactoryFfi, inMemoryDatabasePath);
    final ia = modelo ?? ModeloFalso();
    final gravador = GravadorFalso(permitido: microfonePermitido);
    final tocador = TocadorFalso();
    getIt
      ..registerSingleton<Database>(db)
      ..registerSingleton<ModeloIa>(ia)
      ..registerSingleton<GravadorRepository>(gravador)
      ..registerSingleton<TocadorRepository>(tocador)
      ..registerSingleton<NotificadorRepository>(NotificadorMudo())
      ..registerSingleton<AparelhoRepository>(AparelhoBom());
    await configureDependencies(environment: Environment.test);
    getIt<AppLogger>().exibirNoDebug = false;
    getIt<ConexaoBloc>().consultarSempre = false;
    return Ambiente._(
      banco: db,
      modelo: ia,
      gravador: gravador,
      tocador: tocador,
    );
  }

  /// Carrega o que o app carrega ao abrir, depois das massas de dados.
  Future<void> iniciar({bool pularTutorial = true}) async {
    await carregarDadosIniciais();
    if (pularTutorial) await getIt<TutorialBloc>().encerrar();
  }

  Future<void> encerrar() => banco.close();
}
