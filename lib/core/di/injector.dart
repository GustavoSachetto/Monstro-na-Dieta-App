import 'package:flutter/widgets.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../features/alimentos/data/alimento_repository_impl.dart';
import '../../features/alimentos/presentation/alimentos_controller.dart';
import '../../features/assistente/data/assistente_repository_impl.dart';
import '../../features/assistente/data/audio_do_aparelho.dart';
import '../../features/assistente/data/modelo_gemini.dart';
import '../../features/assistente/domain/audio.dart';
import '../../features/assistente/presentation/reproducao_controller.dart';
import '../../features/suporte/data/suporte_repository_impl.dart';
import '../../features/suporte/domain/suporte_repository.dart';
import '../../features/assistente/domain/agente.dart';
import '../../features/assistente/domain/ferramentas/consultas.dart';
import '../../features/assistente/domain/ferramentas/escritas.dart';
import '../../features/assistente/domain/ferramentas/fontes.dart';
import '../../features/assistente/domain/modelo_ia.dart';
import '../../features/assistente/presentation/assistente_controller.dart';
import '../../features/auth/data/auth_repository_simulado.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/dieta/data/dieta_repository_impl.dart';
import '../../features/dieta/presentation/dieta_controller.dart';
import '../../features/refeicoes/data/refeicao_repository_impl.dart';
import '../../features/refeicoes/domain/servico_refeicoes.dart';
import '../../features/refeicoes/presentation/refeicoes_controller.dart';
import '../../features/treino/data/treino_repository_impl.dart';
import '../../features/treino/domain/servico_treino.dart';
import '../../features/treino/presentation/treino_controller.dart';
import '../../features/utensilios/data/utensilio_repository_impl.dart';
import '../../features/utensilios/presentation/utensilios_controller.dart';
import '../data/dia_local_datasource.dart';
import '../data/diario_sqlite.dart';
import '../data/foto_local_datasource.dart';

/// Monta o app: banco -> repositórios -> serviços -> controladores. Quando
/// houver API própria, basta trocar aqui as implementações dos repositórios.
class Injector {
  Injector(
    Database db, {
    ModeloIa? modelo,
    Gravador? gravador,
    Tocador? tocador,
  }) {
    this.gravador = gravador ?? GravadorDoAparelho();
    suporte = SuporteRepositoryImpl(db);
    final repoAssistente = AssistenteRepositoryImpl(db);
    reproducao = ReproducaoController(
      repoAssistente,
      tocador ?? TocadorDoAparelho(),
    );
    final fotos = FotoLocalDatasource();
    final dias = DiaLocalDatasource();

    final repoAlimentos = AlimentoRepositoryImpl(db, fotos);
    final repoUtensilios = UtensilioRepositoryImpl(db, fotos);
    final repoDieta = DietaRepositoryImpl(db);
    final repoRefeicoes = RefeicaoRepositoryImpl(db, dias, fotos);
    final repoTreino = TreinoRepositoryImpl(db, dias, fotos);

    final servicoRefeicoes = ServicoRefeicoes(
      repoRefeicoes,
      repoAlimentos,
      repoDieta,
    );
    final servicoTreino = ServicoTreino(repoTreino);

    auth = AuthController(AuthRepositorySimulado(db));
    alimentos = AlimentosController(repoAlimentos);
    utensilios = UtensiliosController(repoUtensilios);
    dieta = DietaController(repoDieta);
    refeicoes = RefeicoesController(
      repoRefeicoes,
      servicoRefeicoes,
      alimentos,
      dieta,
    );
    treino = TreinoController(servicoTreino);

    final fontes = Fontes(
      alimentos: repoAlimentos,
      utensilios: repoUtensilios,
      dieta: repoDieta,
      refeicoes: repoRefeicoes,
      servicoRefeicoes: servicoRefeicoes,
      treino: servicoTreino,
    );
    agente = Agente(modelo ?? ModeloGemini(), [
      ...consultas(fontes),
      ...escritas(fontes),
    ], DiarioSqlite(db));
    assistente = AssistenteController(
      repoAssistente,
      agente,
      aoAlterar: recarregarDados,
    );
  }

  late final AuthController auth;
  late final AlimentosController alimentos;
  late final UtensiliosController utensilios;
  late final DietaController dieta;
  late final RefeicoesController refeicoes;
  late final TreinoController treino;
  late final AssistenteController assistente;
  late final Agente agente;
  late final Gravador gravador;
  late final ReproducaoController reproducao;
  late final SuporteRepository suporte;

  Future<void> recarregarDados() async {
    // a dieta vem primeiro: as porções dependem da meta
    await dieta.carregar();
    await alimentos.carregar();
    await utensilios.carregar();
    await refeicoes.carregar();
    await treino.carregar();
  }

  Future<void> carregar() async {
    await auth.carregar();
    await recarregarDados();
    await assistente.carregar();
  }
}

class Deps extends InheritedWidget {
  const Deps({super.key, required this.injector, required super.child});

  final Injector injector;

  static Injector of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<Deps>()!.injector;

  @override
  bool updateShouldNotify(Deps antigo) => injector != antigo.injector;
}
