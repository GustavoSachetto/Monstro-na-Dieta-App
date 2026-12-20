// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:http/http.dart' as _i519;
import 'package:injectable/injectable.dart' as _i526;
import 'package:sqflite_common/sqlite_api.dart' as _i355;

import '../../features/abertura/data/datasource/local/aparelho_local_datasource.dart'
    as _i811;
import '../../features/abertura/data/datasource/local/aparelho_local_datasource_impl.dart'
    as _i600;
import '../../features/abertura/data/datasource/remote/conexao_remote_datasource.dart'
    as _i153;
import '../../features/abertura/data/datasource/remote/conexao_remote_datasource_impl.dart'
    as _i628;
import '../../features/abertura/data/repository/aparelho_repository_impl.dart'
    as _i284;
import '../../features/abertura/domain/repository/aparelho_repository.dart'
    as _i189;
import '../../features/abertura/domain/usecase/observar_mudancas_de_rede_usecase.dart'
    as _i1063;
import '../../features/abertura/domain/usecase/verificar_aparelho_usecase.dart'
    as _i540;
import '../../features/abertura/domain/usecase/verificar_internet_usecase.dart'
    as _i981;
import '../../features/abertura/presentation/bloc/conexao_bloc.dart' as _i969;
import '../../features/alimentos/data/datasource/local/alimento_local_datasource.dart'
    as _i1036;
import '../../features/alimentos/data/datasource/local/alimento_local_datasource_impl.dart'
    as _i462;
import '../../features/alimentos/data/repository/alimento_repository_impl.dart'
    as _i356;
import '../../features/alimentos/domain/repository/alimento_repository.dart'
    as _i737;
import '../../features/alimentos/domain/usecase/excluir_alimento_usecase.dart'
    as _i827;
import '../../features/alimentos/domain/usecase/listar_alimentos_usecase.dart'
    as _i976;
import '../../features/alimentos/domain/usecase/salvar_alimento_usecase.dart'
    as _i348;
import '../../features/alimentos/presentation/bloc/alimentos_bloc.dart'
    as _i166;
import '../../features/assistente/data/datasource/local/assistente_local_datasource.dart'
    as _i676;
import '../../features/assistente/data/datasource/local/assistente_local_datasource_impl.dart'
    as _i327;
import '../../features/assistente/data/datasource/local/audio_local_datasource.dart'
    as _i165;
import '../../features/assistente/data/datasource/local/audio_local_datasource_impl.dart'
    as _i234;
import '../../features/assistente/data/datasource/local/diario_local_datasource.dart'
    as _i343;
import '../../features/assistente/data/datasource/local/diario_local_datasource_impl.dart'
    as _i411;
import '../../features/assistente/data/datasource/remote/gemini_remote_datasource.dart'
    as _i989;
import '../../features/assistente/data/datasource/remote/gemini_remote_datasource_impl.dart'
    as _i136;
import '../../features/assistente/data/repository/assistente_repository_impl.dart'
    as _i258;
import '../../features/assistente/data/repository/diario_alteracoes_impl.dart'
    as _i191;
import '../../features/assistente/data/repository/gravador_repository_impl.dart'
    as _i645;
import '../../features/assistente/data/repository/modelo_gemini.dart' as _i45;
import '../../features/assistente/data/repository/tocador_repository_impl.dart'
    as _i601;
import '../../features/assistente/domain/repository/assistente_repository.dart'
    as _i203;
import '../../features/assistente/domain/repository/diario_alteracoes.dart'
    as _i914;
import '../../features/assistente/domain/repository/gravador_repository.dart'
    as _i222;
import '../../features/assistente/domain/repository/modelo_ia.dart' as _i695;
import '../../features/assistente/domain/repository/tocador_repository.dart'
    as _i44;
import '../../features/assistente/domain/usecase/adicionar_mensagem_usecase.dart'
    as _i362;
import '../../features/assistente/domain/usecase/agente.dart' as _i834;
import '../../features/assistente/domain/usecase/aplicar_acao_usecase.dart'
    as _i727;
import '../../features/assistente/domain/usecase/conversar_usecase.dart'
    as _i60;
import '../../features/assistente/domain/usecase/desfazer_acao_usecase.dart'
    as _i720;
import '../../features/assistente/domain/usecase/ferramentas/catalogo_de_ferramentas.dart'
    as _i983;
import '../../features/assistente/domain/usecase/ferramentas/fontes.dart'
    as _i85;
import '../../features/assistente/domain/usecase/gravar_audio_usecase.dart'
    as _i198;
import '../../features/assistente/domain/usecase/listar_mensagens_usecase.dart'
    as _i261;
import '../../features/assistente/domain/usecase/listar_resumos_usecase.dart'
    as _i56;
import '../../features/assistente/domain/usecase/obter_audio_usecase.dart'
    as _i903;
import '../../features/assistente/domain/usecase/responder_acao_usecase.dart'
    as _i641;
import '../../features/assistente/domain/usecase/resumir_conversa_usecase.dart'
    as _i294;
import '../../features/assistente/domain/usecase/salvar_resumo_usecase.dart'
    as _i917;
import '../../features/assistente/domain/usecase/tocar_audio_usecase.dart'
    as _i1019;
import '../../features/assistente/presentation/bloc/assistente_bloc.dart'
    as _i821;
import '../../features/assistente/presentation/bloc/gravacao_bloc.dart'
    as _i338;
import '../../features/assistente/presentation/bloc/reproducao_bloc.dart'
    as _i391;
import '../../features/auth/data/datasource/local/sessao_local_datasource.dart'
    as _i1072;
import '../../features/auth/data/datasource/local/sessao_local_datasource_impl.dart'
    as _i91;
import '../../features/auth/data/repository/auth_repository_impl.dart' as _i409;
import '../../features/auth/domain/repository/auth_repository.dart' as _i961;
import '../../features/auth/domain/usecase/entrar_com_google_usecase.dart'
    as _i607;
import '../../features/auth/domain/usecase/entrar_com_senha_usecase.dart'
    as _i279;
import '../../features/auth/domain/usecase/obter_sessao_usecase.dart' as _i862;
import '../../features/auth/domain/usecase/sair_usecase.dart' as _i196;
import '../../features/auth/domain/usecase/validar_email_usecase.dart'
    as _i1026;
import '../../features/auth/domain/usecase/validar_senha_usecase.dart' as _i426;
import '../../features/auth/presentation/bloc/auth_bloc.dart' as _i797;
import '../../features/dia/data/datasource/local/dia_local_datasource.dart'
    as _i81;
import '../../features/dia/data/datasource/local/dia_local_datasource_impl.dart'
    as _i767;
import '../../features/dieta/data/datasource/local/dieta_local_datasource.dart'
    as _i251;
import '../../features/dieta/data/datasource/local/dieta_local_datasource_impl.dart'
    as _i665;
import '../../features/dieta/data/repository/dieta_repository_impl.dart'
    as _i823;
import '../../features/dieta/domain/repository/dieta_repository.dart' as _i884;
import '../../features/dieta/domain/usecase/meta_atual_usecase.dart' as _i842;
import '../../features/dieta/domain/usecase/obter_usuario_usecase.dart' as _i33;
import '../../features/dieta/domain/usecase/salvar_avaliacao_usecase.dart'
    as _i762;
import '../../features/dieta/domain/usecase/salvar_meta_usecase.dart' as _i700;
import '../../features/dieta/domain/usecase/salvar_usuario_usecase.dart'
    as _i840;
import '../../features/dieta/domain/usecase/ultima_avaliacao_usecase.dart'
    as _i729;
import '../../features/dieta/presentation/bloc/dieta_bloc.dart' as _i812;
import '../../features/foto/data/datasource/local/foto_local_datasource.dart'
    as _i640;
import '../../features/foto/data/datasource/local/foto_local_datasource_impl.dart'
    as _i177;
import '../../features/idioma/data/datasource/local/idioma_local_datasource.dart'
    as _i945;
import '../../features/idioma/data/datasource/local/idioma_local_datasource_impl.dart'
    as _i877;
import '../../features/idioma/data/repository/idioma_repository_impl.dart'
    as _i878;
import '../../features/idioma/domain/repository/idioma_repository.dart'
    as _i1059;
import '../../features/idioma/domain/usecase/obter_idioma_usecase.dart'
    as _i980;
import '../../features/idioma/domain/usecase/salvar_idioma_usecase.dart'
    as _i954;
import '../../features/idioma/presentation/bloc/idioma_bloc.dart' as _i175;
import '../../features/notificacoes/data/datasource/local/notificador_local_datasource.dart'
    as _i984;
import '../../features/notificacoes/data/datasource/local/notificador_local_datasource_impl.dart'
    as _i54;
import '../../features/notificacoes/data/repository/notificador_repository_impl.dart'
    as _i1002;
import '../../features/notificacoes/domain/repository/notificador_repository.dart'
    as _i55;
import '../../features/notificacoes/domain/usecase/agendar_lembretes_usecase.dart'
    as _i858;
import '../../features/notificacoes/domain/usecase/cancelar_lembretes_usecase.dart'
    as _i696;
import '../../features/notificacoes/domain/usecase/montar_lembretes_usecase.dart'
    as _i286;
import '../../features/notificacoes/presentation/bloc/agenda_de_lembretes.dart'
    as _i262;
import '../../features/refeicoes/data/datasource/local/refeicao_local_datasource.dart'
    as _i20;
import '../../features/refeicoes/data/datasource/local/refeicao_local_datasource_impl.dart'
    as _i941;
import '../../features/refeicoes/data/repository/refeicao_repository_impl.dart'
    as _i163;
import '../../features/refeicoes/domain/repository/refeicao_repository.dart'
    as _i238;
import '../../features/refeicoes/domain/usecase/adicionar_alimento_na_refeicao_usecase.dart'
    as _i289;
import '../../features/refeicoes/domain/usecase/adicionar_refeicao_usecase.dart'
    as _i30;
import '../../features/refeicoes/domain/usecase/concluir_refeicao_usecase.dart'
    as _i513;
import '../../features/refeicoes/domain/usecase/definir_quantidade_na_refeicao_usecase.dart'
    as _i548;
import '../../features/refeicoes/domain/usecase/desfazer_refeicao_usecase.dart'
    as _i308;
import '../../features/refeicoes/domain/usecase/excluir_refeicao_usecase.dart'
    as _i1067;
import '../../features/refeicoes/domain/usecase/listar_refeicoes_usecase.dart'
    as _i39;
import '../../features/refeicoes/domain/usecase/listar_registros_do_dia_usecase.dart'
    as _i186;
import '../../features/refeicoes/domain/usecase/mover_refeicao_usecase.dart'
    as _i869;
import '../../features/refeicoes/domain/usecase/obter_dia_usecase.dart'
    as _i466;
import '../../features/refeicoes/domain/usecase/obter_painel_do_dia_usecase.dart'
    as _i743;
import '../../features/refeicoes/domain/usecase/registrar_refeicao_usecase.dart'
    as _i475;
import '../../features/refeicoes/domain/usecase/remover_alimento_da_refeicao_usecase.dart'
    as _i635;
import '../../features/refeicoes/domain/usecase/resumir_dias_usecase.dart'
    as _i894;
import '../../features/refeicoes/domain/usecase/salvar_treino_do_dia_usecase.dart'
    as _i977;
import '../../features/refeicoes/domain/usecase/validar_nome_refeicao_usecase.dart'
    as _i793;
import '../../features/refeicoes/presentation/bloc/refeicoes_bloc.dart'
    as _i549;
import '../../features/suporte/data/datasource/local/suporte_local_datasource.dart'
    as _i394;
import '../../features/suporte/data/datasource/local/suporte_local_datasource_impl.dart'
    as _i488;
import '../../features/suporte/data/repository/suporte_repository_impl.dart'
    as _i950;
import '../../features/suporte/domain/repository/suporte_repository.dart'
    as _i864;
import '../../features/suporte/domain/usecase/adicionar_mensagem_suporte_usecase.dart'
    as _i868;
import '../../features/suporte/domain/usecase/listar_mensagens_suporte_usecase.dart'
    as _i108;
import '../../features/suporte/presentation/bloc/suporte_bloc.dart' as _i719;
import '../../features/treino/data/datasource/local/treino_local_datasource.dart'
    as _i483;
import '../../features/treino/data/datasource/local/treino_local_datasource_impl.dart'
    as _i846;
import '../../features/treino/data/repository/treino_repository_impl.dart'
    as _i395;
import '../../features/treino/domain/repository/treino_repository.dart'
    as _i307;
import '../../features/treino/domain/usecase/adicionar_exercicio_usecase.dart'
    as _i742;
import '../../features/treino/domain/usecase/adicionar_maquina_usecase.dart'
    as _i65;
import '../../features/treino/domain/usecase/excluir_exercicio_usecase.dart'
    as _i504;
import '../../features/treino/domain/usecase/excluir_maquina_usecase.dart'
    as _i795;
import '../../features/treino/domain/usecase/listar_dias_com_treino_usecase.dart'
    as _i501;
import '../../features/treino/domain/usecase/listar_exercicios_concluidos_usecase.dart'
    as _i92;
import '../../features/treino/domain/usecase/listar_exercicios_usecase.dart'
    as _i131;
import '../../features/treino/domain/usecase/listar_feitos_hoje_usecase.dart'
    as _i314;
import '../../features/treino/domain/usecase/listar_grupos_usecase.dart'
    as _i1032;
import '../../features/treino/domain/usecase/listar_maquinas_usecase.dart'
    as _i295;
import '../../features/treino/domain/usecase/marcar_exercicio_usecase.dart'
    as _i495;
import '../../features/treino/domain/usecase/obter_plano_usecase.dart' as _i955;
import '../../features/treino/domain/usecase/reordenar_fila_usecase.dart'
    as _i624;
import '../../features/treino/domain/usecase/salvar_modelo_usecase.dart'
    as _i484;
import '../../features/treino/domain/usecase/separar_treino_usecase.dart'
    as _i69;
import '../../features/treino/presentation/bloc/treino_bloc.dart' as _i237;
import '../../features/tutorial/data/datasource/local/tutorial_local_datasource.dart'
    as _i115;
import '../../features/tutorial/data/datasource/local/tutorial_local_datasource_impl.dart'
    as _i759;
import '../../features/tutorial/data/repository/tutorial_repository_impl.dart'
    as _i210;
import '../../features/tutorial/domain/repository/tutorial_repository.dart'
    as _i181;
import '../../features/tutorial/domain/usecase/marcar_tutorial_visto_usecase.dart'
    as _i505;
import '../../features/tutorial/domain/usecase/verificar_tutorial_visto_usecase.dart'
    as _i489;
import '../../features/tutorial/presentation/bloc/tutorial_bloc.dart' as _i744;
import '../../features/utensilios/data/datasource/local/utensilio_local_datasource.dart'
    as _i178;
import '../../features/utensilios/data/datasource/local/utensilio_local_datasource_impl.dart'
    as _i1007;
import '../../features/utensilios/data/repository/utensilio_repository_impl.dart'
    as _i779;
import '../../features/utensilios/domain/repository/utensilio_repository.dart'
    as _i664;
import '../../features/utensilios/domain/usecase/excluir_utensilio_usecase.dart'
    as _i615;
import '../../features/utensilios/domain/usecase/listar_utensilios_usecase.dart'
    as _i786;
import '../../features/utensilios/domain/usecase/salvar_utensilio_usecase.dart'
    as _i718;
import '../../features/utensilios/presentation/bloc/utensilios_bloc.dart'
    as _i901;
import '../client/auth_interceptor.dart' as _i854;
import '../client/rest_client.dart' as _i856;
import '../log/app_logger.dart' as _i564;
import '../log/data/log_local_datasource.dart' as _i330;
import '../log/data/log_local_datasource_impl.dart' as _i953;
import '../log/data/log_origem_provider.dart' as _i705;
import '../log/data/log_origem_provider_impl.dart' as _i119;
import '../log/data/log_repository_impl.dart' as _i450;
import '../log/entity/log_repository.dart' as _i87;
import 'register_module.dart' as _i291;

const String _prod = 'prod';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i1026.ValidarEmailUseCase>(
      () => const _i1026.ValidarEmailUseCase(),
    );
    gh.factory<_i426.ValidarSenhaUseCase>(
      () => const _i426.ValidarSenhaUseCase(),
    );
    gh.factory<_i286.MontarLembretesUseCase>(
      () => const _i286.MontarLembretesUseCase(),
    );
    gh.lazySingleton<_i854.AuthInterceptor>(() => _i854.AuthInterceptor());
    gh.lazySingleton<_i519.Client>(() => registerModule.httpClient);
    gh.lazySingleton<_i705.LogOrigemProvider>(
      () => _i119.LogOrigemProviderImpl(),
    );
    gh.lazySingleton<_i640.FotoLocalDataSource>(
      () => _i177.FotoLocalDataSourceImpl(),
    );
    gh.lazySingleton<_i81.DiaLocalDataSource>(
      () => _i767.DiaLocalDataSourceImpl(),
    );
    gh.lazySingleton<_i165.TocadorLocalDataSource>(
      () => _i234.TocadorLocalDataSourceImpl(),
      registerFor: {_prod},
    );
    await gh.lazySingletonAsync<_i355.Database>(
      () => registerModule.database,
      registerFor: {_prod},
      preResolve: true,
    );
    gh.lazySingleton<_i811.AparelhoLocalDataSource>(
      () => _i600.AparelhoLocalDataSourceImpl(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i165.GravadorLocalDataSource>(
      () => _i234.GravadorLocalDataSourceImpl(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i44.TocadorRepository>(
      () => _i601.TocadorRepositoryImpl(gh<_i165.TocadorLocalDataSource>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i984.NotificadorLocalDataSource>(
      () => _i54.NotificadorLocalDataSourceImpl(),
      registerFor: {_prod},
    );
    gh.factory<_i1019.TocarAudioUseCase>(
      () => _i1019.TocarAudioUseCase(gh<_i44.TocadorRepository>()),
    );
    gh.lazySingleton<_i178.UtensilioLocalDataSource>(
      () => _i1007.UtensilioLocalDataSourceImpl(
        gh<_i355.Database>(),
        gh<_i640.FotoLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i945.IdiomaLocalDataSource>(
      () => _i877.IdiomaLocalDataSourceImpl(gh<_i355.Database>()),
    );
    gh.lazySingleton<_i1059.IdiomaRepository>(
      () => _i878.IdiomaRepositoryImpl(gh<_i945.IdiomaLocalDataSource>()),
    );
    gh.lazySingleton<_i394.SuporteLocalDataSource>(
      () => _i488.SuporteLocalDataSourceImpl(gh<_i355.Database>()),
    );
    gh.lazySingleton<_i115.TutorialLocalDataSource>(
      () => _i759.TutorialLocalDataSourceImpl(gh<_i355.Database>()),
    );
    gh.lazySingleton<_i55.NotificadorRepository>(
      () => _i1002.NotificadorRepositoryImpl(
        gh<_i984.NotificadorLocalDataSource>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i1036.AlimentoLocalDataSource>(
      () => _i462.AlimentoLocalDataSourceImpl(
        gh<_i355.Database>(),
        gh<_i640.FotoLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i343.DiarioLocalDataSource>(
      () => _i411.DiarioLocalDataSourceImpl(gh<_i355.Database>()),
    );
    gh.lazySingleton<_i330.LogLocalDataSource>(
      () => _i953.LogLocalDataSourceImpl(gh<_i355.Database>()),
    );
    gh.lazySingleton<_i676.AssistenteLocalDataSource>(
      () => _i327.AssistenteLocalDataSourceImpl(gh<_i355.Database>()),
    );
    gh.lazySingleton<_i251.DietaLocalDataSource>(
      () => _i665.DietaLocalDataSourceImpl(gh<_i355.Database>()),
    );
    gh.lazySingleton<_i1072.SessaoLocalDataSource>(
      () => _i91.SessaoLocalDataSourceImpl(gh<_i355.Database>()),
    );
    gh.lazySingleton<_i20.RefeicaoLocalDataSource>(
      () => _i941.RefeicaoLocalDataSourceImpl(
        gh<_i355.Database>(),
        gh<_i81.DiaLocalDataSource>(),
        gh<_i640.FotoLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i181.TutorialRepository>(
      () => _i210.TutorialRepositoryImpl(gh<_i115.TutorialLocalDataSource>()),
    );
    gh.lazySingleton<_i222.GravadorRepository>(
      () => _i645.GravadorRepositoryImpl(gh<_i165.GravadorLocalDataSource>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i483.TreinoLocalDataSource>(
      () => _i846.TreinoLocalDataSourceImpl(
        gh<_i355.Database>(),
        gh<_i81.DiaLocalDataSource>(),
        gh<_i640.FotoLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i307.TreinoRepository>(
      () => _i395.TreinoRepositoryImpl(gh<_i483.TreinoLocalDataSource>()),
    );
    gh.lazySingleton<_i961.AuthRepository>(
      () => _i409.AuthRepositoryImpl(gh<_i1072.SessaoLocalDataSource>()),
    );
    gh.factory<_i980.ObterIdiomaUseCase>(
      () => _i980.ObterIdiomaUseCase(gh<_i1059.IdiomaRepository>()),
    );
    gh.factory<_i954.SalvarIdiomaUseCase>(
      () => _i954.SalvarIdiomaUseCase(gh<_i1059.IdiomaRepository>()),
    );
    gh.lazySingleton<_i884.DietaRepository>(
      () => _i823.DietaRepositoryImpl(gh<_i251.DietaLocalDataSource>()),
    );
    gh.lazySingleton<_i664.UtensilioRepository>(
      () => _i779.UtensilioRepositoryImpl(gh<_i178.UtensilioLocalDataSource>()),
    );
    gh.lazySingleton<_i238.RefeicaoRepository>(
      () => _i163.RefeicaoRepositoryImpl(gh<_i20.RefeicaoLocalDataSource>()),
    );
    gh.factory<_i607.EntrarComGoogleUseCase>(
      () => _i607.EntrarComGoogleUseCase(gh<_i961.AuthRepository>()),
    );
    gh.factory<_i279.EntrarComSenhaUseCase>(
      () => _i279.EntrarComSenhaUseCase(gh<_i961.AuthRepository>()),
    );
    gh.factory<_i862.ObterSessaoUseCase>(
      () => _i862.ObterSessaoUseCase(gh<_i961.AuthRepository>()),
    );
    gh.factory<_i196.SairUseCase>(
      () => _i196.SairUseCase(gh<_i961.AuthRepository>()),
    );
    gh.lazySingleton<_i864.SuporteRepository>(
      () => _i950.SuporteRepositoryImpl(gh<_i394.SuporteLocalDataSource>()),
    );
    gh.lazySingleton<_i203.AssistenteRepository>(
      () =>
          _i258.AssistenteRepositoryImpl(gh<_i676.AssistenteLocalDataSource>()),
    );
    gh.factory<_i198.GravarAudioUseCase>(
      () => _i198.GravarAudioUseCase(gh<_i222.GravadorRepository>()),
    );
    gh.factory<_i742.AdicionarExercicioUseCase>(
      () => _i742.AdicionarExercicioUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i65.AdicionarMaquinaUseCase>(
      () => _i65.AdicionarMaquinaUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i504.ExcluirExercicioUseCase>(
      () => _i504.ExcluirExercicioUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i795.ExcluirMaquinaUseCase>(
      () => _i795.ExcluirMaquinaUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i501.ListarDiasComTreinoUseCase>(
      () => _i501.ListarDiasComTreinoUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i92.ListarExerciciosConcluidosUseCase>(
      () =>
          _i92.ListarExerciciosConcluidosUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i131.ListarExerciciosUseCase>(
      () => _i131.ListarExerciciosUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i314.ListarFeitosHojeUseCase>(
      () => _i314.ListarFeitosHojeUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i1032.ListarGruposUseCase>(
      () => _i1032.ListarGruposUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i295.ListarMaquinasUseCase>(
      () => _i295.ListarMaquinasUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i955.ObterPlanoUseCase>(
      () => _i955.ObterPlanoUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i624.ReordenarFilaUseCase>(
      () => _i624.ReordenarFilaUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i484.SalvarModeloUseCase>(
      () => _i484.SalvarModeloUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.factory<_i69.SepararTreinoUseCase>(
      () => _i69.SepararTreinoUseCase(gh<_i307.TreinoRepository>()),
    );
    gh.lazySingleton<_i914.DiarioAlteracoes>(
      () => _i191.DiarioAlteracoesImpl(gh<_i343.DiarioLocalDataSource>()),
    );
    gh.factory<_i362.AdicionarMensagemUseCase>(
      () => _i362.AdicionarMensagemUseCase(gh<_i203.AssistenteRepository>()),
    );
    gh.factory<_i261.ListarMensagensUseCase>(
      () => _i261.ListarMensagensUseCase(gh<_i203.AssistenteRepository>()),
    );
    gh.factory<_i56.ListarResumosUseCase>(
      () => _i56.ListarResumosUseCase(gh<_i203.AssistenteRepository>()),
    );
    gh.factory<_i903.ObterAudioUseCase>(
      () => _i903.ObterAudioUseCase(gh<_i203.AssistenteRepository>()),
    );
    gh.factory<_i641.ResponderAcaoUseCase>(
      () => _i641.ResponderAcaoUseCase(gh<_i203.AssistenteRepository>()),
    );
    gh.factory<_i917.SalvarResumoUseCase>(
      () => _i917.SalvarResumoUseCase(gh<_i203.AssistenteRepository>()),
    );
    gh.factory<_i858.AgendarLembretesUseCase>(
      () => _i858.AgendarLembretesUseCase(gh<_i55.NotificadorRepository>()),
    );
    gh.factory<_i696.CancelarLembretesUseCase>(
      () => _i696.CancelarLembretesUseCase(gh<_i55.NotificadorRepository>()),
    );
    gh.lazySingleton<_i737.AlimentoRepository>(
      () => _i356.AlimentoRepositoryImpl(gh<_i1036.AlimentoLocalDataSource>()),
    );
    gh.factory<_i289.AdicionarAlimentoNaRefeicaoUseCase>(
      () => _i289.AdicionarAlimentoNaRefeicaoUseCase(
        gh<_i238.RefeicaoRepository>(),
      ),
    );
    gh.factory<_i548.DefinirQuantidadeNaRefeicaoUseCase>(
      () => _i548.DefinirQuantidadeNaRefeicaoUseCase(
        gh<_i238.RefeicaoRepository>(),
      ),
    );
    gh.factory<_i308.DesfazerRefeicaoUseCase>(
      () => _i308.DesfazerRefeicaoUseCase(gh<_i238.RefeicaoRepository>()),
    );
    gh.factory<_i1067.ExcluirRefeicaoUseCase>(
      () => _i1067.ExcluirRefeicaoUseCase(gh<_i238.RefeicaoRepository>()),
    );
    gh.factory<_i39.ListarRefeicoesUseCase>(
      () => _i39.ListarRefeicoesUseCase(gh<_i238.RefeicaoRepository>()),
    );
    gh.factory<_i186.ListarRegistrosDoDiaUseCase>(
      () => _i186.ListarRegistrosDoDiaUseCase(gh<_i238.RefeicaoRepository>()),
    );
    gh.factory<_i869.MoverRefeicaoUseCase>(
      () => _i869.MoverRefeicaoUseCase(gh<_i238.RefeicaoRepository>()),
    );
    gh.factory<_i466.ObterDiaUseCase>(
      () => _i466.ObterDiaUseCase(gh<_i238.RefeicaoRepository>()),
    );
    gh.factory<_i475.RegistrarRefeicaoUseCase>(
      () => _i475.RegistrarRefeicaoUseCase(gh<_i238.RefeicaoRepository>()),
    );
    gh.factory<_i635.RemoverAlimentoDaRefeicaoUseCase>(
      () => _i635.RemoverAlimentoDaRefeicaoUseCase(
        gh<_i238.RefeicaoRepository>(),
      ),
    );
    gh.factory<_i894.ResumirDiasUseCase>(
      () => _i894.ResumirDiasUseCase(gh<_i238.RefeicaoRepository>()),
    );
    gh.factory<_i977.SalvarTreinoDoDiaUseCase>(
      () => _i977.SalvarTreinoDoDiaUseCase(gh<_i238.RefeicaoRepository>()),
    );
    gh.factory<_i793.ValidarNomeRefeicaoUseCase>(
      () => _i793.ValidarNomeRefeicaoUseCase(gh<_i238.RefeicaoRepository>()),
    );
    gh.factory<_i827.ExcluirAlimentoUseCase>(
      () => _i827.ExcluirAlimentoUseCase(gh<_i737.AlimentoRepository>()),
    );
    gh.factory<_i976.ListarAlimentosUseCase>(
      () => _i976.ListarAlimentosUseCase(gh<_i737.AlimentoRepository>()),
    );
    gh.factory<_i348.SalvarAlimentoUseCase>(
      () => _i348.SalvarAlimentoUseCase(gh<_i737.AlimentoRepository>()),
    );
    gh.lazySingleton<_i87.LogRepository>(
      () => _i450.LogRepositoryImpl(
        gh<_i330.LogLocalDataSource>(),
        gh<_i705.LogOrigemProvider>(),
      ),
    );
    gh.factory<_i495.MarcarExercicioUseCase>(
      () => _i495.MarcarExercicioUseCase(
        gh<_i307.TreinoRepository>(),
        gh<_i314.ListarFeitosHojeUseCase>(),
      ),
    );
    gh.factory<_i743.ObterPainelDoDiaUseCase>(
      () => _i743.ObterPainelDoDiaUseCase(
        gh<_i238.RefeicaoRepository>(),
        gh<_i737.AlimentoRepository>(),
        gh<_i884.DietaRepository>(),
      ),
    );
    gh.factory<_i615.ExcluirUtensilioUseCase>(
      () => _i615.ExcluirUtensilioUseCase(gh<_i664.UtensilioRepository>()),
    );
    gh.factory<_i786.ListarUtensiliosUseCase>(
      () => _i786.ListarUtensiliosUseCase(gh<_i664.UtensilioRepository>()),
    );
    gh.factory<_i718.SalvarUtensilioUseCase>(
      () => _i718.SalvarUtensilioUseCase(gh<_i664.UtensilioRepository>()),
    );
    gh.factory<_i505.MarcarTutorialVistoUseCase>(
      () => _i505.MarcarTutorialVistoUseCase(gh<_i181.TutorialRepository>()),
    );
    gh.factory<_i489.VerificarTutorialVistoUseCase>(
      () => _i489.VerificarTutorialVistoUseCase(gh<_i181.TutorialRepository>()),
    );
    gh.factory<_i842.MetaAtualUseCase>(
      () => _i842.MetaAtualUseCase(gh<_i884.DietaRepository>()),
    );
    gh.factory<_i33.ObterUsuarioUseCase>(
      () => _i33.ObterUsuarioUseCase(gh<_i884.DietaRepository>()),
    );
    gh.factory<_i762.SalvarAvaliacaoUseCase>(
      () => _i762.SalvarAvaliacaoUseCase(gh<_i884.DietaRepository>()),
    );
    gh.factory<_i700.SalvarMetaUseCase>(
      () => _i700.SalvarMetaUseCase(gh<_i884.DietaRepository>()),
    );
    gh.factory<_i840.SalvarUsuarioUseCase>(
      () => _i840.SalvarUsuarioUseCase(gh<_i884.DietaRepository>()),
    );
    gh.factory<_i729.UltimaAvaliacaoUseCase>(
      () => _i729.UltimaAvaliacaoUseCase(gh<_i884.DietaRepository>()),
    );
    gh.factory<_i868.AdicionarMensagemSuporteUseCase>(
      () =>
          _i868.AdicionarMensagemSuporteUseCase(gh<_i864.SuporteRepository>()),
    );
    gh.factory<_i108.ListarMensagensSuporteUseCase>(
      () => _i108.ListarMensagensSuporteUseCase(gh<_i864.SuporteRepository>()),
    );
    gh.lazySingleton<_i564.AppLogger>(
      () => _i564.AppLogger(
        gh<_i87.LogRepository>(),
        gh<_i705.LogOrigemProvider>(),
      ),
    );
    gh.lazySingleton<_i166.AlimentosBloc>(
      () => _i166.AlimentosBloc(
        gh<_i564.AppLogger>(),
        gh<_i976.ListarAlimentosUseCase>(),
        gh<_i348.SalvarAlimentoUseCase>(),
        gh<_i827.ExcluirAlimentoUseCase>(),
      ),
    );
    gh.factory<_i513.ConcluirRefeicaoUseCase>(
      () => _i513.ConcluirRefeicaoUseCase(
        gh<_i238.RefeicaoRepository>(),
        gh<_i743.ObterPainelDoDiaUseCase>(),
      ),
    );
    gh.factory<_i30.AdicionarRefeicaoUseCase>(
      () => _i30.AdicionarRefeicaoUseCase(
        gh<_i238.RefeicaoRepository>(),
        gh<_i793.ValidarNomeRefeicaoUseCase>(),
      ),
    );
    gh.lazySingleton<_i85.Fontes>(
      () => _i85.Fontes(
        alimentos: gh<_i737.AlimentoRepository>(),
        utensilios: gh<_i664.UtensilioRepository>(),
        dieta: gh<_i884.DietaRepository>(),
        refeicoes: gh<_i238.RefeicaoRepository>(),
        treino: gh<_i307.TreinoRepository>(),
        painel: gh<_i743.ObterPainelDoDiaUseCase>(),
        concluirRefeicao: gh<_i513.ConcluirRefeicaoUseCase>(),
        desfazerRefeicao: gh<_i308.DesfazerRefeicaoUseCase>(),
        validarNomeRefeicao: gh<_i793.ValidarNomeRefeicaoUseCase>(),
        adicionarRefeicao: gh<_i30.AdicionarRefeicaoUseCase>(),
        excluirRefeicao: gh<_i1067.ExcluirRefeicaoUseCase>(),
        salvarTreinoDoDia: gh<_i977.SalvarTreinoDoDiaUseCase>(),
        adicionarAlimentoNaRefeicao:
            gh<_i289.AdicionarAlimentoNaRefeicaoUseCase>(),
        removerAlimentoDaRefeicao: gh<_i635.RemoverAlimentoDaRefeicaoUseCase>(),
        marcarExercicio: gh<_i495.MarcarExercicioUseCase>(),
        listarFeitosHoje: gh<_i314.ListarFeitosHojeUseCase>(),
        adicionarExercicio: gh<_i742.AdicionarExercicioUseCase>(),
      ),
    );
    gh.lazySingleton<_i175.IdiomaBloc>(
      () => _i175.IdiomaBloc(
        gh<_i564.AppLogger>(),
        gh<_i980.ObterIdiomaUseCase>(),
        gh<_i954.SalvarIdiomaUseCase>(),
      ),
    );
    gh.lazySingleton<_i812.DietaBloc>(
      () => _i812.DietaBloc(
        gh<_i564.AppLogger>(),
        gh<_i33.ObterUsuarioUseCase>(),
        gh<_i840.SalvarUsuarioUseCase>(),
        gh<_i729.UltimaAvaliacaoUseCase>(),
        gh<_i762.SalvarAvaliacaoUseCase>(),
        gh<_i842.MetaAtualUseCase>(),
        gh<_i700.SalvarMetaUseCase>(),
      ),
    );
    gh.lazySingleton<_i549.RefeicoesBloc>(
      () => _i549.RefeicoesBloc(
        gh<_i564.AppLogger>(),
        gh<_i39.ListarRefeicoesUseCase>(),
        gh<_i186.ListarRegistrosDoDiaUseCase>(),
        gh<_i466.ObterDiaUseCase>(),
        gh<_i894.ResumirDiasUseCase>(),
        gh<_i513.ConcluirRefeicaoUseCase>(),
        gh<_i308.DesfazerRefeicaoUseCase>(),
        gh<_i475.RegistrarRefeicaoUseCase>(),
        gh<_i30.AdicionarRefeicaoUseCase>(),
        gh<_i1067.ExcluirRefeicaoUseCase>(),
        gh<_i869.MoverRefeicaoUseCase>(),
        gh<_i289.AdicionarAlimentoNaRefeicaoUseCase>(),
        gh<_i635.RemoverAlimentoDaRefeicaoUseCase>(),
        gh<_i548.DefinirQuantidadeNaRefeicaoUseCase>(),
        gh<_i977.SalvarTreinoDoDiaUseCase>(),
        gh<_i166.AlimentosBloc>(),
        gh<_i812.DietaBloc>(),
      ),
    );
    gh.lazySingleton<_i901.UtensiliosBloc>(
      () => _i901.UtensiliosBloc(
        gh<_i564.AppLogger>(),
        gh<_i786.ListarUtensiliosUseCase>(),
        gh<_i718.SalvarUtensilioUseCase>(),
        gh<_i615.ExcluirUtensilioUseCase>(),
      ),
    );
    gh.factory<_i719.SuporteBloc>(
      () => _i719.SuporteBloc(
        gh<_i564.AppLogger>(),
        gh<_i108.ListarMensagensSuporteUseCase>(),
        gh<_i868.AdicionarMensagemSuporteUseCase>(),
      ),
    );
    gh.lazySingleton<_i744.TutorialBloc>(
      () => _i744.TutorialBloc(
        gh<_i564.AppLogger>(),
        gh<_i489.VerificarTutorialVistoUseCase>(),
        gh<_i505.MarcarTutorialVistoUseCase>(),
      ),
    );
    gh.factory<_i338.GravacaoBloc>(
      () => _i338.GravacaoBloc(
        gh<_i564.AppLogger>(),
        gh<_i198.GravarAudioUseCase>(),
      ),
    );
    gh.lazySingleton<_i391.ReproducaoBloc>(
      () => _i391.ReproducaoBloc(
        gh<_i564.AppLogger>(),
        gh<_i903.ObterAudioUseCase>(),
        gh<_i1019.TocarAudioUseCase>(),
      ),
    );
    gh.lazySingleton<_i797.AuthBloc>(
      () => _i797.AuthBloc(
        gh<_i564.AppLogger>(),
        gh<_i862.ObterSessaoUseCase>(),
        gh<_i279.EntrarComSenhaUseCase>(),
        gh<_i607.EntrarComGoogleUseCase>(),
        gh<_i196.SairUseCase>(),
        gh<_i1026.ValidarEmailUseCase>(),
        gh<_i426.ValidarSenhaUseCase>(),
      ),
    );
    gh.lazySingleton<_i237.TreinoBloc>(
      () => _i237.TreinoBloc(
        gh<_i564.AppLogger>(),
        gh<_i1032.ListarGruposUseCase>(),
        gh<_i295.ListarMaquinasUseCase>(),
        gh<_i955.ObterPlanoUseCase>(),
        gh<_i131.ListarExerciciosUseCase>(),
        gh<_i314.ListarFeitosHojeUseCase>(),
        gh<_i501.ListarDiasComTreinoUseCase>(),
        gh<_i495.MarcarExercicioUseCase>(),
        gh<_i742.AdicionarExercicioUseCase>(),
        gh<_i504.ExcluirExercicioUseCase>(),
        gh<_i484.SalvarModeloUseCase>(),
        gh<_i69.SepararTreinoUseCase>(),
        gh<_i65.AdicionarMaquinaUseCase>(),
        gh<_i795.ExcluirMaquinaUseCase>(),
      ),
    );
    gh.lazySingleton<_i856.RestClient>(
      () => _i856.RestClientImpl(
        gh<_i519.Client>(),
        gh<_i854.AuthInterceptor>(),
        gh<_i564.AppLogger>(),
      ),
    );
    gh.lazySingleton<_i983.CatalogoDeFerramentas>(
      () => _i983.CatalogoDeFerramentas(gh<_i85.Fontes>()),
    );
    gh.lazySingleton<_i262.AgendaDeLembretes>(
      () => _i262.AgendaDeLembretes(
        gh<_i797.AuthBloc>(),
        gh<_i549.RefeicoesBloc>(),
        gh<_i564.AppLogger>(),
        gh<_i175.IdiomaBloc>(),
        gh<_i286.MontarLembretesUseCase>(),
        gh<_i858.AgendarLembretesUseCase>(),
        gh<_i696.CancelarLembretesUseCase>(),
      ),
    );
    gh.lazySingleton<_i153.ConexaoRemoteDataSource>(
      () => _i628.ConexaoRemoteDataSourceImpl(gh<_i856.RestClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i989.GeminiRemoteDataSource>(
      () => _i136.GeminiRemoteDataSourceImpl(gh<_i856.RestClient>()),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i695.ModeloIa>(
      () => _i45.ModeloGemini.padrao(
        gh<_i989.GeminiRemoteDataSource>(),
        gh<_i564.AppLogger>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i189.AparelhoRepository>(
      () => _i284.AparelhoRepositoryImpl(
        gh<_i811.AparelhoLocalDataSource>(),
        gh<_i153.ConexaoRemoteDataSource>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i834.Agente>(
      () => _i834.Agente(
        gh<_i695.ModeloIa>(),
        gh<_i983.CatalogoDeFerramentas>(),
        gh<_i914.DiarioAlteracoes>(),
      ),
    );
    gh.factory<_i1063.ObservarMudancasDeRedeUseCase>(
      () =>
          _i1063.ObservarMudancasDeRedeUseCase(gh<_i189.AparelhoRepository>()),
    );
    gh.factory<_i540.VerificarAparelhoUseCase>(
      () => _i540.VerificarAparelhoUseCase(gh<_i189.AparelhoRepository>()),
    );
    gh.factory<_i981.VerificarInternetUseCase>(
      () => _i981.VerificarInternetUseCase(gh<_i189.AparelhoRepository>()),
    );
    gh.factory<_i727.AplicarAcaoUseCase>(
      () => _i727.AplicarAcaoUseCase(gh<_i834.Agente>()),
    );
    gh.factory<_i60.ConversarUseCase>(
      () => _i60.ConversarUseCase(gh<_i834.Agente>()),
    );
    gh.factory<_i720.DesfazerAcaoUseCase>(
      () => _i720.DesfazerAcaoUseCase(gh<_i834.Agente>()),
    );
    gh.factory<_i294.ResumirConversaUseCase>(
      () => _i294.ResumirConversaUseCase(gh<_i834.Agente>()),
    );
    gh.lazySingleton<_i969.ConexaoBloc>(
      () => _i969.ConexaoBloc(
        gh<_i564.AppLogger>(),
        gh<_i540.VerificarAparelhoUseCase>(),
        gh<_i981.VerificarInternetUseCase>(),
        gh<_i1063.ObservarMudancasDeRedeUseCase>(),
      ),
    );
    gh.lazySingleton<_i821.AssistenteBloc>(
      () => _i821.AssistenteBloc(
        gh<_i564.AppLogger>(),
        gh<_i261.ListarMensagensUseCase>(),
        gh<_i362.AdicionarMensagemUseCase>(),
        gh<_i903.ObterAudioUseCase>(),
        gh<_i56.ListarResumosUseCase>(),
        gh<_i917.SalvarResumoUseCase>(),
        gh<_i641.ResponderAcaoUseCase>(),
        gh<_i60.ConversarUseCase>(),
        gh<_i294.ResumirConversaUseCase>(),
        gh<_i727.AplicarAcaoUseCase>(),
        gh<_i720.DesfazerAcaoUseCase>(),
        gh<_i812.DietaBloc>(),
        gh<_i166.AlimentosBloc>(),
        gh<_i901.UtensiliosBloc>(),
        gh<_i549.RefeicoesBloc>(),
        gh<_i237.TreinoBloc>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}
