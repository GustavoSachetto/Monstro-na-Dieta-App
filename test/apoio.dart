import 'package:monstro_na_dieta/core/database/app_database.dart';
import 'package:monstro_na_dieta/core/injection/carga_inicial.dart';
import 'package:monstro_na_dieta/core/log/app_logger.dart';
import 'package:monstro_na_dieta/core/log/data/log_origem_provider.dart';
import 'package:monstro_na_dieta/core/log/entity/evento_log.dart';
import 'package:monstro_na_dieta/core/log/entity/log_repository.dart';
import 'package:monstro_na_dieta/core/log/entity/lote_log.dart';
import 'package:monstro_na_dieta/core/log/entity/nivel_log.dart';
import 'package:monstro_na_dieta/core/log/entity/origem_log.dart';
import 'package:monstro_na_dieta/core/injection/injection.dart';
import 'package:monstro_na_dieta/features/abertura/domain/entity/condicoes_aparelho.dart';
import 'package:monstro_na_dieta/features/abertura/domain/repository/aparelho_repository.dart';
import 'package:monstro_na_dieta/features/abertura/presentation/bloc/conexao_bloc.dart';
import 'package:monstro_na_dieta/features/alimentos/presentation/bloc/alimentos_bloc.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/gravador_repository.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/modelo_ia.dart';
import 'package:monstro_na_dieta/features/assistente/domain/repository/tocador_repository.dart';
import 'package:monstro_na_dieta/features/assistente/domain/usecase/agente.dart';
import 'package:monstro_na_dieta/features/assistente/presentation/bloc/assistente_bloc.dart';
import 'package:monstro_na_dieta/features/assistente/presentation/bloc/reproducao_bloc.dart';
import 'package:monstro_na_dieta/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:monstro_na_dieta/features/dieta/presentation/bloc/dieta_bloc.dart';
import 'package:monstro_na_dieta/features/idioma/presentation/bloc/idioma_bloc.dart';
import 'package:monstro_na_dieta/features/notificacoes/domain/entity/lembrete.dart';
import 'package:monstro_na_dieta/features/notificacoes/domain/repository/notificador_repository.dart';
import 'package:monstro_na_dieta/core/utils/result.dart';
import 'package:monstro_na_dieta/features/refeicoes/presentation/bloc/refeicoes_bloc.dart';
import 'package:monstro_na_dieta/features/treino/presentation/bloc/treino_bloc.dart';
import 'package:monstro_na_dieta/features/tutorial/presentation/bloc/tutorial_bloc.dart';
import 'package:monstro_na_dieta/features/utensilios/presentation/bloc/utensilios_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'audio_falso.dart';
import 'modelo_falso.dart';

class App {
  IdiomaBloc get idioma => getIt();
  AuthBloc get auth => getIt();
  AlimentosBloc get alimentos => getIt();
  UtensiliosBloc get utensilios => getIt();
  DietaBloc get dieta => getIt();
  RefeicoesBloc get refeicoes => getIt();
  TreinoBloc get treino => getIt();
  AssistenteBloc get assistente => getIt();
  Agente get agente => getIt();
  TutorialBloc get tutorial => getIt();
  ConexaoBloc get conexao => getIt();
  ReproducaoBloc get reproducao => getIt();

  Future<void> recarregarDados() => assistente.recarregarDados();
}

Future<(Database, App)> abrirApp({
  ModeloIa? modelo,
  GravadorRepository? gravador,
  TocadorRepository? tocador,
}) async {
  sqfliteFfiInit();
  await getIt.reset();
  final db = await abrirBanco(databaseFactoryFfi, inMemoryDatabasePath);
  getIt
    ..registerSingleton<Database>(db)
    ..registerSingleton<ModeloIa>(modelo ?? ModeloFalso())
    ..registerSingleton<GravadorRepository>(gravador ?? GravadorFalso())
    ..registerSingleton<TocadorRepository>(tocador ?? TocadorFalso())
    ..registerSingleton<NotificadorRepository>(NotificadorMudo())
    ..registerSingleton<AparelhoRepository>(AparelhoBom());
  await configureDependencies(environment: Environment.test);
  final app = App();
  getIt<AppLogger>().exibirNoDebug = false;
  app.conexao.consultarSempre = false;
  await carregarDadosIniciais();
  await app.tutorial.encerrar();
  return (db, app);
}

class NotificadorMudo implements NotificadorRepository {
  @override
  Future<Result<void>> agendar(
    List<Lembrete> lembretes,
    CanalNotificacao canal,
  ) async => const Success(null);

  @override
  Future<Result<void>> cancelar() async => const Success(null);
}

class AparelhoBom implements AparelhoRepository {
  @override
  Future<Result<CondicoesAparelho>> verificar() async =>
      const Success(CondicoesAparelho(temInternet: true));

  @override
  Future<Result<bool>> temInternet() async => const Success(true);

  @override
  Stream<void> get mudancasDeRede => const Stream.empty();
}

AppLogger loggerMudo() =>
    AppLogger(_LogsMudos(), _OrigemMuda())..exibirNoDebug = false;

class _LogsMudos implements LogRepository {
  @override
  Future<void> registrar(EventoLog evento) async {}

  @override
  Future<List<EventoLog>> eventos({
    NivelLog? nivel,
    bool soPendentes = false,
  }) async => const [];

  @override
  Future<List<LoteLog>> montarLotes({
    NivelLog? nivel = NivelLog.erro,
    int limite = 200,
  }) async => const [];

  @override
  Future<void> marcarEnviados(Iterable<String> idsDeEventos) async {}

  @override
  Future<void> limpar({required DateTime antesDe}) async {}
}

class _OrigemMuda implements LogOrigemProvider {
  @override
  Future<void> iniciar() async {}

  @override
  Future<OrigemLog> origem() async => const OrigemLog(
    tipo: 'mobile',
    plataforma: 'teste',
    versao: '0',
    compilacao: '0',
    ambiente: 'desenvolvimento',
    dispositivo: DispositivoLog(sistemaOperacional: '0', modelo: 'teste'),
    rede: RedeLog(tipo: 'wifi', vpnAtiva: false),
  );
}
