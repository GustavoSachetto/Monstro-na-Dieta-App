import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @salvar.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get salvar;

  /// No description provided for @voltar.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get voltar;

  /// No description provided for @fechar.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get fechar;

  /// No description provided for @editar.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get editar;

  /// No description provided for @pronto.
  ///
  /// In pt, this message translates to:
  /// **'Pronto'**
  String get pronto;

  /// No description provided for @excluir.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get excluir;

  /// No description provided for @cancelar.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancelar;

  /// No description provided for @hoje.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get hoje;

  /// No description provided for @ontem.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get ontem;

  /// No description provided for @proximo.
  ///
  /// In pt, this message translates to:
  /// **'Próximo'**
  String get proximo;

  /// No description provided for @nome.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get nome;

  /// No description provided for @enviar.
  ///
  /// In pt, this message translates to:
  /// **'Enviar'**
  String get enviar;

  /// No description provided for @escrevaMensagem.
  ///
  /// In pt, this message translates to:
  /// **'Escreva sua mensagem'**
  String get escrevaMensagem;

  /// No description provided for @semMedidas.
  ///
  /// In pt, this message translates to:
  /// **'Sem medidas'**
  String get semMedidas;

  /// No description provided for @mostrarSenha.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar senha'**
  String get mostrarSenha;

  /// No description provided for @ocultarSenha.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar senha'**
  String get ocultarSenha;

  /// No description provided for @carregando.
  ///
  /// In pt, this message translates to:
  /// **'Carregando'**
  String get carregando;

  /// No description provided for @contagemDe.
  ///
  /// In pt, this message translates to:
  /// **'{atual} de {total}'**
  String contagemDe(int atual, int total);

  /// No description provided for @sobreOApp.
  ///
  /// In pt, this message translates to:
  /// **'Sobre o app'**
  String get sobreOApp;

  /// No description provided for @versao.
  ///
  /// In pt, this message translates to:
  /// **'Versão {versao}'**
  String versao(String versao);

  /// No description provided for @internetReconectada.
  ///
  /// In pt, this message translates to:
  /// **'Internet reconectada!'**
  String get internetReconectada;

  /// No description provided for @internetDesconectada.
  ///
  /// In pt, this message translates to:
  /// **'Internet desconectada.'**
  String get internetDesconectada;

  /// No description provided for @menuTreino.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get menuTreino;

  /// No description provided for @menuUtensilios.
  ///
  /// In pt, this message translates to:
  /// **'Utensílios'**
  String get menuUtensilios;

  /// No description provided for @menuRefeicoes.
  ///
  /// In pt, this message translates to:
  /// **'Refeições'**
  String get menuRefeicoes;

  /// No description provided for @menuAlimentos.
  ///
  /// In pt, this message translates to:
  /// **'Alimentos'**
  String get menuAlimentos;

  /// No description provided for @menuConfig.
  ///
  /// In pt, this message translates to:
  /// **'Config'**
  String get menuConfig;

  /// No description provided for @falarComTonhao.
  ///
  /// In pt, this message translates to:
  /// **'Falar com o Tonhão'**
  String get falarComTonhao;

  /// No description provided for @tonhaoPrecisaInternet.
  ///
  /// In pt, this message translates to:
  /// **'O Tonhão precisa de internet.'**
  String get tonhaoPrecisaInternet;

  /// No description provided for @configuracoes.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get configuracoes;

  /// No description provided for @dieta.
  ///
  /// In pt, this message translates to:
  /// **'Dieta'**
  String get dieta;

  /// No description provided for @conta.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get conta;

  /// No description provided for @idioma.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get idioma;

  /// No description provided for @idade.
  ///
  /// In pt, this message translates to:
  /// **'Idade'**
  String get idade;

  /// No description provided for @sexo.
  ///
  /// In pt, this message translates to:
  /// **'Sexo'**
  String get sexo;

  /// No description provided for @masculino.
  ///
  /// In pt, this message translates to:
  /// **'Masculino'**
  String get masculino;

  /// No description provided for @feminino.
  ///
  /// In pt, this message translates to:
  /// **'Feminino'**
  String get feminino;

  /// No description provided for @dataUltimaAvaliacao.
  ///
  /// In pt, this message translates to:
  /// **'Data da última avaliação'**
  String get dataUltimaAvaliacao;

  /// No description provided for @alturaCm.
  ///
  /// In pt, this message translates to:
  /// **'Altura (cm)'**
  String get alturaCm;

  /// No description provided for @pesoAtual.
  ///
  /// In pt, this message translates to:
  /// **'Peso atual'**
  String get pesoAtual;

  /// No description provided for @pesoObjetivo.
  ///
  /// In pt, this message translates to:
  /// **'Peso objetivo'**
  String get pesoObjetivo;

  /// No description provided for @calendarioLegenda.
  ///
  /// In pt, this message translates to:
  /// **'Verde forte: cumprido · verde claro: parcial'**
  String get calendarioLegenda;

  /// No description provided for @diasCumpridos.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 dia cumprido} other{{n} dias cumpridos}} no mês'**
  String diasCumpridos(int n);

  /// No description provided for @diasDeTreino.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 dia de treino} other{{n} dias de treino}} no mês'**
  String diasDeTreino(int n);

  /// No description provided for @proteina.
  ///
  /// In pt, this message translates to:
  /// **'Proteína'**
  String get proteina;

  /// No description provided for @carboidrato.
  ///
  /// In pt, this message translates to:
  /// **'Carboidrato'**
  String get carboidrato;

  /// No description provided for @gordura.
  ///
  /// In pt, this message translates to:
  /// **'Gordura'**
  String get gordura;

  /// No description provided for @calorias.
  ///
  /// In pt, this message translates to:
  /// **'Calorias'**
  String get calorias;

  /// No description provided for @referenciaDiaria.
  ///
  /// In pt, this message translates to:
  /// **'Referência diária'**
  String get referenciaDiaria;

  /// No description provided for @objetivo.
  ///
  /// In pt, this message translates to:
  /// **'Objetivo'**
  String get objetivo;

  /// No description provided for @biotipo.
  ///
  /// In pt, this message translates to:
  /// **'Biotipo'**
  String get biotipo;

  /// No description provided for @naoAlteraCustomizada.
  ///
  /// In pt, this message translates to:
  /// **' Não altera a meta customizada.'**
  String get naoAlteraCustomizada;

  /// No description provided for @caloriasPorDia.
  ///
  /// In pt, this message translates to:
  /// **'Calorias por dia'**
  String get caloriasPorDia;

  /// No description provided for @calculadoCom.
  ///
  /// In pt, this message translates to:
  /// **'calculado com {peso} kg · {sexo}'**
  String calculadoCom(String peso, String sexo);

  /// No description provided for @objetivoMassa.
  ///
  /// In pt, this message translates to:
  /// **'Ganho de massa'**
  String get objetivoMassa;

  /// No description provided for @objetivoGordura.
  ///
  /// In pt, this message translates to:
  /// **'Perda de gordura'**
  String get objetivoGordura;

  /// No description provided for @objetivoCustom.
  ///
  /// In pt, this message translates to:
  /// **'Customizada'**
  String get objetivoCustom;

  /// No description provided for @biotipoEcto.
  ///
  /// In pt, this message translates to:
  /// **'Ectomorfo'**
  String get biotipoEcto;

  /// No description provided for @biotipoMeso.
  ///
  /// In pt, this message translates to:
  /// **'Mesomorfo'**
  String get biotipoMeso;

  /// No description provided for @biotipoEndo.
  ///
  /// In pt, this message translates to:
  /// **'Endomorfo'**
  String get biotipoEndo;

  /// No description provided for @dicaEcto.
  ///
  /// In pt, this message translates to:
  /// **'Magro, com dificuldade de ganhar peso: +1 g/kg de carboidrato.'**
  String get dicaEcto;

  /// No description provided for @dicaMeso.
  ///
  /// In pt, this message translates to:
  /// **'Atlético, ganha e perde peso com facilidade: sem ajuste.'**
  String get dicaMeso;

  /// No description provided for @dicaEndo.
  ///
  /// In pt, this message translates to:
  /// **'Acumula gordura com facilidade: -0,5 g/kg de carboidrato.'**
  String get dicaEndo;

  /// No description provided for @treineiMalucao.
  ///
  /// In pt, this message translates to:
  /// **'Treinei malucão'**
  String get treineiMalucao;

  /// No description provided for @kcalParaRepor.
  ///
  /// In pt, this message translates to:
  /// **'+{kcal} kcal para repor hoje · toque para ajustar'**
  String kcalParaRepor(int kcal);

  /// No description provided for @informeCaloriasGastas.
  ///
  /// In pt, this message translates to:
  /// **'informe as calorias gastas'**
  String get informeCaloriasGastas;

  /// No description provided for @todasConcluidas.
  ///
  /// In pt, this message translates to:
  /// **'Todas as refeições de hoje já foram concluídas. Para repor, adicione uma nova refeição.'**
  String get todasConcluidas;

  /// No description provided for @caloriasGastasHoje.
  ///
  /// In pt, this message translates to:
  /// **'Calorias gastas hoje (kcal)'**
  String get caloriasGastasHoje;

  /// No description provided for @reporNoDia.
  ///
  /// In pt, this message translates to:
  /// **'Repor no dia'**
  String get reporNoDia;

  /// No description provided for @valorEntre1e5000.
  ///
  /// In pt, this message translates to:
  /// **'Informe um valor entre 1 e 5000.'**
  String get valorEntre1e5000;

  /// No description provided for @removerTreinoHoje.
  ///
  /// In pt, this message translates to:
  /// **'Remover treino de hoje'**
  String get removerTreinoHoje;

  /// No description provided for @refeicoes.
  ///
  /// In pt, this message translates to:
  /// **'Refeições'**
  String get refeicoes;

  /// No description provided for @novaRefeicao.
  ///
  /// In pt, this message translates to:
  /// **'Nova refeição'**
  String get novaRefeicao;

  /// No description provided for @porcentagemDaMetaDoDia.
  ///
  /// In pt, this message translates to:
  /// **'Porcentagem da meta do dia'**
  String get porcentagemDaMetaDoDia;

  /// No description provided for @adicionarEm.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar em {nome}'**
  String adicionarEm(String nome);

  /// No description provided for @buscarAlimento.
  ///
  /// In pt, this message translates to:
  /// **'Buscar alimento'**
  String get buscarAlimento;

  /// No description provided for @nenhumAlimentoEncontrado.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum alimento encontrado.'**
  String get nenhumAlimentoEncontrado;

  /// No description provided for @quantidadeEm.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade ({unidade})'**
  String quantidadeEm(String unidade);

  /// No description provided for @salvarQuantidade.
  ///
  /// In pt, this message translates to:
  /// **'Salvar quantidade'**
  String get salvarQuantidade;

  /// No description provided for @quantidadeInvalida.
  ///
  /// In pt, this message translates to:
  /// **'Informe uma quantidade válida.'**
  String get quantidadeInvalida;

  /// No description provided for @voltarAoAutomatico.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao automático'**
  String get voltarAoAutomatico;

  /// No description provided for @semVolumeMedido.
  ///
  /// In pt, this message translates to:
  /// **'Esse alimento ainda não tem volume medido. Cadastre-o com as fotos com a trena.'**
  String get semVolumeMedido;

  /// No description provided for @cadastreUmaColher.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre uma colher em Utensílios.'**
  String get cadastreUmaColher;

  /// No description provided for @colherRasa.
  ///
  /// In pt, this message translates to:
  /// **'Colher rasa, valor aproximado.'**
  String get colherRasa;

  /// No description provided for @pedirAoTonhao.
  ///
  /// In pt, this message translates to:
  /// **'Pedir ao Tonhão'**
  String get pedirAoTonhao;

  /// No description provided for @perguntaColheres.
  ///
  /// In pt, this message translates to:
  /// **'Quantas colheres são {quantidade} {unidade} de {alimento}?'**
  String perguntaColheres(String quantidade, String unidade, String alimento);

  /// No description provided for @menosDeMeia.
  ///
  /// In pt, this message translates to:
  /// **'menos de ½'**
  String get menosDeMeia;

  /// No description provided for @percentualDaMeta.
  ///
  /// In pt, this message translates to:
  /// **'{pct}% da meta'**
  String percentualDaMeta(int pct);

  /// No description provided for @extraTreino.
  ///
  /// In pt, this message translates to:
  /// **' · +{kcal} kcal treino'**
  String extraTreino(int kcal);

  /// No description provided for @concluida.
  ///
  /// In pt, this message translates to:
  /// **'Concluída'**
  String get concluida;

  /// No description provided for @concluir.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get concluir;

  /// No description provided for @excluirPergunta.
  ///
  /// In pt, this message translates to:
  /// **'Excluir?'**
  String get excluirPergunta;

  /// No description provided for @desfazerVoltarPlanejado.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer e voltar ao planejado'**
  String get desfazerVoltarPlanejado;

  /// No description provided for @comiFora.
  ///
  /// In pt, this message translates to:
  /// **'Comi fora'**
  String get comiFora;

  /// No description provided for @adicionarAlimento.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar alimento'**
  String get adicionarAlimento;

  /// No description provided for @subir.
  ///
  /// In pt, this message translates to:
  /// **'Subir {nome}'**
  String subir(String nome);

  /// No description provided for @descer.
  ///
  /// In pt, this message translates to:
  /// **'Descer {nome}'**
  String descer(String nome);

  /// No description provided for @nenhumAlimentoEscolhido.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum alimento escolhido.'**
  String get nenhumAlimentoEscolhido;

  /// No description provided for @colAlimento.
  ///
  /// In pt, this message translates to:
  /// **'ALIMENTO'**
  String get colAlimento;

  /// No description provided for @colProteina.
  ///
  /// In pt, this message translates to:
  /// **'PROT'**
  String get colProteina;

  /// No description provided for @colCarbo.
  ///
  /// In pt, this message translates to:
  /// **'CARB'**
  String get colCarbo;

  /// No description provided for @colGordura.
  ///
  /// In pt, this message translates to:
  /// **'GORD'**
  String get colGordura;

  /// No description provided for @colKcal.
  ///
  /// In pt, this message translates to:
  /// **'KCAL'**
  String get colKcal;

  /// No description provided for @remover.
  ///
  /// In pt, this message translates to:
  /// **'Remover {nome}'**
  String remover(String nome);

  /// No description provided for @total.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @metaDoDia.
  ///
  /// In pt, this message translates to:
  /// **'Meta do dia'**
  String get metaDoDia;

  /// No description provided for @metaTreino.
  ///
  /// In pt, this message translates to:
  /// **' · +{kcal} kcal de treino'**
  String metaTreino(int kcal);

  /// No description provided for @detalhes.
  ///
  /// In pt, this message translates to:
  /// **'Detalhes'**
  String get detalhes;

  /// No description provided for @foraDeCasa.
  ///
  /// In pt, this message translates to:
  /// **'{nome} fora de casa'**
  String foraDeCasa(String nome);

  /// No description provided for @estimandoPrato.
  ///
  /// In pt, this message translates to:
  /// **'Estimando o prato usando sua mão como referência...'**
  String get estimandoPrato;

  /// No description provided for @exemploPrato.
  ///
  /// In pt, this message translates to:
  /// **'Exemplo da POC: estes itens não são lidos da sua foto. Ajuste as quantidades.'**
  String get exemploPrato;

  /// No description provided for @pesoTotalPrato.
  ///
  /// In pt, this message translates to:
  /// **'Peso total do prato (g)'**
  String get pesoTotalPrato;

  /// No description provided for @estimado.
  ///
  /// In pt, this message translates to:
  /// **'Estimado: {peso}'**
  String estimado(int peso);

  /// No description provided for @soAComida.
  ///
  /// In pt, this message translates to:
  /// **'Só a comida, sem o prato, como na balança do por quilo.'**
  String get soAComida;

  /// No description provided for @menosItem.
  ///
  /// In pt, this message translates to:
  /// **'Menos {nome}'**
  String menosItem(String nome);

  /// No description provided for @maisItem.
  ///
  /// In pt, this message translates to:
  /// **'Mais {nome}'**
  String maisItem(String nome);

  /// No description provided for @substituirRefeicao.
  ///
  /// In pt, this message translates to:
  /// **'Substituir {nome}'**
  String substituirRefeicao(String nome);

  /// No description provided for @pratoTutu.
  ///
  /// In pt, this message translates to:
  /// **'Tutu de feijão'**
  String get pratoTutu;

  /// No description provided for @pratoOvo.
  ///
  /// In pt, this message translates to:
  /// **'Ovo frito'**
  String get pratoOvo;

  /// No description provided for @pratoCouve.
  ///
  /// In pt, this message translates to:
  /// **'Couve refogada'**
  String get pratoCouve;

  /// No description provided for @pratoLinguica.
  ///
  /// In pt, this message translates to:
  /// **'Linguiça'**
  String get pratoLinguica;

  /// No description provided for @pratoCostelinha.
  ///
  /// In pt, this message translates to:
  /// **'Costelinha'**
  String get pratoCostelinha;

  /// No description provided for @pratoTorresmo.
  ///
  /// In pt, this message translates to:
  /// **'Torresmo'**
  String get pratoTorresmo;

  /// No description provided for @pratoMandioca.
  ///
  /// In pt, this message translates to:
  /// **'Mandioca frita'**
  String get pratoMandioca;

  /// No description provided for @deNomeARefeicao.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome à refeição.'**
  String get deNomeARefeicao;

  /// No description provided for @refeicaoRepetida.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma refeição com esse nome.'**
  String get refeicaoRepetida;

  /// No description provided for @alimentos.
  ///
  /// In pt, this message translates to:
  /// **'Alimentos'**
  String get alimentos;

  /// No description provided for @novoAlimento.
  ///
  /// In pt, this message translates to:
  /// **'Novo alimento'**
  String get novoAlimento;

  /// No description provided for @editarAlimento.
  ///
  /// In pt, this message translates to:
  /// **'Editar alimento'**
  String get editarAlimento;

  /// No description provided for @unidadeUn.
  ///
  /// In pt, this message translates to:
  /// **'unidade'**
  String get unidadeUn;

  /// No description provided for @preenchaAlimento.
  ///
  /// In pt, this message translates to:
  /// **'Preencha nome, quantidade e valores nutricionais.'**
  String get preenchaAlimento;

  /// No description provided for @alimentoRepetido.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um alimento com esse nome.'**
  String get alimentoRepetido;

  /// No description provided for @iaMediu.
  ///
  /// In pt, this message translates to:
  /// **'IA mediu: {c} × {l} × {a} cm (valores fictícios nesta POC).'**
  String iaMediu(String c, String l, String a);

  /// No description provided for @valoresRotulo.
  ///
  /// In pt, this message translates to:
  /// **'Valores do rótulo: exemplo fixo nesta POC, não vêm da sua foto.'**
  String get valoresRotulo;

  /// No description provided for @confiraValores.
  ///
  /// In pt, this message translates to:
  /// **'Confira os valores (sem rótulo, preencha à mão)'**
  String get confiraValores;

  /// No description provided for @quantidadeReferencia.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade de referência'**
  String get quantidadeReferencia;

  /// No description provided for @unidadeDeMedida.
  ///
  /// In pt, this message translates to:
  /// **'Unidade de medida'**
  String get unidadeDeMedida;

  /// No description provided for @carboidratoG.
  ///
  /// In pt, this message translates to:
  /// **'Carboidrato (g)'**
  String get carboidratoG;

  /// No description provided for @gorduraG.
  ///
  /// In pt, this message translates to:
  /// **'Gordura (g)'**
  String get gorduraG;

  /// No description provided for @proteinaG.
  ///
  /// In pt, this message translates to:
  /// **'Proteína (g)'**
  String get proteinaG;

  /// No description provided for @caloriaKcal.
  ///
  /// In pt, this message translates to:
  /// **'Caloria (kcal)'**
  String get caloriaKcal;

  /// No description provided for @seloProteina.
  ///
  /// In pt, this message translates to:
  /// **'P'**
  String get seloProteina;

  /// No description provided for @seloCarbo.
  ///
  /// In pt, this message translates to:
  /// **'C'**
  String get seloCarbo;

  /// No description provided for @seloGordura.
  ///
  /// In pt, this message translates to:
  /// **'G'**
  String get seloGordura;

  /// No description provided for @resumoMacros.
  ///
  /// In pt, this message translates to:
  /// **'P {p} g · C {c} g · G {g} g'**
  String resumoMacros(int p, int c, int g);

  /// No description provided for @utensilios.
  ///
  /// In pt, this message translates to:
  /// **'Utensílios'**
  String get utensilios;

  /// No description provided for @recipientes.
  ///
  /// In pt, this message translates to:
  /// **'Recipientes'**
  String get recipientes;

  /// No description provided for @colheres.
  ///
  /// In pt, this message translates to:
  /// **'Colheres'**
  String get colheres;

  /// No description provided for @buscarColher.
  ///
  /// In pt, this message translates to:
  /// **'Buscar colher'**
  String get buscarColher;

  /// No description provided for @buscarRecipiente.
  ///
  /// In pt, this message translates to:
  /// **'Buscar recipiente'**
  String get buscarRecipiente;

  /// No description provided for @novaColher.
  ///
  /// In pt, this message translates to:
  /// **'Nova colher'**
  String get novaColher;

  /// No description provided for @novoRecipiente.
  ///
  /// In pt, this message translates to:
  /// **'Novo recipiente'**
  String get novoRecipiente;

  /// No description provided for @nadaEncontrado.
  ///
  /// In pt, this message translates to:
  /// **'Nada encontrado.'**
  String get nadaEncontrado;

  /// No description provided for @gramasDeAgua.
  ///
  /// In pt, this message translates to:
  /// **'{g} g de água'**
  String gramasDeAgua(String g);

  /// No description provided for @editarColher.
  ///
  /// In pt, this message translates to:
  /// **'Editar colher'**
  String get editarColher;

  /// No description provided for @editarRecipiente.
  ///
  /// In pt, this message translates to:
  /// **'Editar recipiente'**
  String get editarRecipiente;

  /// No description provided for @iaAnalisando.
  ///
  /// In pt, this message translates to:
  /// **'IA analisando as fotos...'**
  String get iaAnalisando;

  /// No description provided for @iaMediuBalanca.
  ///
  /// In pt, this message translates to:
  /// **'IA mediu: {c} × {l} × {a} cm (valores fictícios nesta POC). Peso lido na balança: exemplo fixo, confira abaixo.'**
  String iaMediuBalanca(String c, String l, String a);

  /// No description provided for @capacidadeMl.
  ///
  /// In pt, this message translates to:
  /// **'Capacidade (ml)'**
  String get capacidadeMl;

  /// No description provided for @pesoDaAgua.
  ///
  /// In pt, this message translates to:
  /// **'Peso da água na balança (g)'**
  String get pesoDaAgua;

  /// No description provided for @comprimentoCm.
  ///
  /// In pt, this message translates to:
  /// **'Comprimento (cm)'**
  String get comprimentoCm;

  /// No description provided for @larguraCm.
  ///
  /// In pt, this message translates to:
  /// **'Largura (cm)'**
  String get larguraCm;

  /// No description provided for @deUmNome.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome'**
  String get deUmNome;

  /// No description provided for @informeNomeCapacidade.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome e a capacidade.'**
  String get informeNomeCapacidade;

  /// No description provided for @treino.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get treino;

  /// No description provided for @meuTreino.
  ///
  /// In pt, this message translates to:
  /// **'Meu treino'**
  String get meuTreino;

  /// No description provided for @maquinas.
  ///
  /// In pt, this message translates to:
  /// **'Máquinas'**
  String get maquinas;

  /// No description provided for @novaMaquina.
  ///
  /// In pt, this message translates to:
  /// **'Nova máquina'**
  String get novaMaquina;

  /// No description provided for @fotografarMaquina.
  ///
  /// In pt, this message translates to:
  /// **'Fotografar máquina'**
  String get fotografarMaquina;

  /// No description provided for @nenhumaMaquina.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma máquina no catálogo.'**
  String get nenhumaMaquina;

  /// No description provided for @modeloAjustar.
  ///
  /// In pt, this message translates to:
  /// **'Modelo de treino: {letras} · Ajustar'**
  String modeloAjustar(String letras);

  /// No description provided for @treinoLetra.
  ///
  /// In pt, this message translates to:
  /// **'Treino {letra}'**
  String treinoLetra(String letra);

  /// No description provided for @feitosDe.
  ///
  /// In pt, this message translates to:
  /// **'{feitos} de {total} concluídos'**
  String feitosDe(int feitos, int total);

  /// No description provided for @toqueEditar.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Editar para adicionar.'**
  String get toqueEditar;

  /// No description provided for @adicionarExercicio.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar exercício'**
  String get adicionarExercicio;

  /// No description provided for @excluirNome.
  ///
  /// In pt, this message translates to:
  /// **'Excluir {nome}'**
  String excluirNome(String nome);

  /// No description provided for @concluirNome.
  ///
  /// In pt, this message translates to:
  /// **'Concluir {nome}'**
  String concluirNome(String nome);

  /// No description provided for @novoExercicio.
  ///
  /// In pt, this message translates to:
  /// **'Novo exercício'**
  String get novoExercicio;

  /// No description provided for @exercicio.
  ///
  /// In pt, this message translates to:
  /// **'Exercício'**
  String get exercicio;

  /// No description provided for @repeticao.
  ///
  /// In pt, this message translates to:
  /// **'Repetição'**
  String get repeticao;

  /// No description provided for @preenchaExercicio.
  ///
  /// In pt, this message translates to:
  /// **'Preencha o exercício e a repetição.'**
  String get preenchaExercicio;

  /// No description provided for @modeloDeTreino.
  ///
  /// In pt, this message translates to:
  /// **'Modelo de treino'**
  String get modeloDeTreino;

  /// No description provided for @toqueNaLetra.
  ///
  /// In pt, this message translates to:
  /// **'Toque na letra para mudar o grupo de treino.'**
  String get toqueNaLetra;

  /// No description provided for @cadastreMaquinas.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre as máquinas na aba Máquinas para separar o treino.'**
  String get cadastreMaquinas;

  /// No description provided for @substituirTreino.
  ///
  /// In pt, this message translates to:
  /// **'Substituir o treino atual? Toque de novo'**
  String get substituirTreino;

  /// No description provided for @separarTreino.
  ///
  /// In pt, this message translates to:
  /// **'Separar meu treino'**
  String get separarTreino;

  /// No description provided for @queMaquina.
  ///
  /// In pt, this message translates to:
  /// **'Que máquina é essa?'**
  String get queMaquina;

  /// No description provided for @exemploMaquina.
  ///
  /// In pt, this message translates to:
  /// **'Exemplo da POC: o nome sugerido não vem da foto. Confirme ou escolha outro.'**
  String get exemploMaquina;

  /// No description provided for @grupoMuscular.
  ///
  /// In pt, this message translates to:
  /// **'Grupo muscular'**
  String get grupoMuscular;

  /// No description provided for @adicionarAoCatalogo.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar ao catálogo'**
  String get adicionarAoCatalogo;

  /// No description provided for @deNomeAMaquina.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome à máquina.'**
  String get deNomeAMaquina;

  /// No description provided for @maquinaRepetida.
  ///
  /// In pt, this message translates to:
  /// **'Essa máquina já está no catálogo.'**
  String get maquinaRepetida;

  /// No description provided for @grupoPeito.
  ///
  /// In pt, this message translates to:
  /// **'Peito'**
  String get grupoPeito;

  /// No description provided for @grupoCostas.
  ///
  /// In pt, this message translates to:
  /// **'Costas'**
  String get grupoCostas;

  /// No description provided for @grupoPernas.
  ///
  /// In pt, this message translates to:
  /// **'Pernas'**
  String get grupoPernas;

  /// No description provided for @grupoOmbro.
  ///
  /// In pt, this message translates to:
  /// **'Ombro'**
  String get grupoOmbro;

  /// No description provided for @grupoBiceps.
  ///
  /// In pt, this message translates to:
  /// **'Bíceps'**
  String get grupoBiceps;

  /// No description provided for @grupoTriceps.
  ///
  /// In pt, this message translates to:
  /// **'Tríceps'**
  String get grupoTriceps;

  /// No description provided for @grupoAbdomen.
  ///
  /// In pt, this message translates to:
  /// **'Abdômen'**
  String get grupoAbdomen;

  /// No description provided for @naoAbriuCamera.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir a câmera. Use a galeria.'**
  String get naoAbriuCamera;

  /// No description provided for @passoDe.
  ///
  /// In pt, this message translates to:
  /// **'Passo {atual} de {total}'**
  String passoDe(int atual, int total);

  /// No description provided for @vamosLa.
  ///
  /// In pt, this message translates to:
  /// **'Vamos lá'**
  String get vamosLa;

  /// No description provided for @usarDaGaleria.
  ///
  /// In pt, this message translates to:
  /// **'Usar da galeria'**
  String get usarDaGaleria;

  /// No description provided for @cadastrarSemFoto.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar sem foto'**
  String get cadastrarSemFoto;

  /// No description provided for @ficouBoa.
  ///
  /// In pt, this message translates to:
  /// **'Ficou boa?'**
  String get ficouBoa;

  /// No description provided for @tirarOutra.
  ///
  /// In pt, this message translates to:
  /// **'Tirar outra'**
  String get tirarOutra;

  /// No description provided for @usarFoto.
  ///
  /// In pt, this message translates to:
  /// **'Usar foto'**
  String get usarFoto;

  /// No description provided for @tirarFoto.
  ///
  /// In pt, this message translates to:
  /// **'Tirar foto'**
  String get tirarFoto;

  /// No description provided for @pularFoto.
  ///
  /// In pt, this message translates to:
  /// **'Pular esta foto'**
  String get pularFoto;

  /// No description provided for @naoTemRotulo.
  ///
  /// In pt, this message translates to:
  /// **'Não tem rótulo'**
  String get naoTemRotulo;

  /// No description provided for @naoPrecisoMedir.
  ///
  /// In pt, this message translates to:
  /// **'Não preciso medir'**
  String get naoPrecisoMedir;

  /// No description provided for @fotoDeFrente.
  ///
  /// In pt, this message translates to:
  /// **'Foto de frente'**
  String get fotoDeFrente;

  /// No description provided for @fotoNaDiagonal.
  ///
  /// In pt, this message translates to:
  /// **'Foto na diagonal'**
  String get fotoNaDiagonal;

  /// No description provided for @deCimaComTrena.
  ///
  /// In pt, this message translates to:
  /// **'De cima, com a trena'**
  String get deCimaComTrena;

  /// No description provided for @deLadoTrenaEmPe.
  ///
  /// In pt, this message translates to:
  /// **'De lado, com a trena em pé'**
  String get deLadoTrenaEmPe;

  /// No description provided for @baseNaMesa.
  ///
  /// In pt, this message translates to:
  /// **'Base na mesa, trena em pé ao lado'**
  String get baseNaMesa;

  /// No description provided for @numeroNoTracejado.
  ///
  /// In pt, this message translates to:
  /// **'Número do visor dentro do tracejado'**
  String get numeroNoTracejado;

  /// No description provided for @recipienteFrenteMini.
  ///
  /// In pt, this message translates to:
  /// **'Centralize o recipiente no tracejado'**
  String get recipienteFrenteMini;

  /// No description provided for @recipienteFrente.
  ///
  /// In pt, this message translates to:
  /// **'Esta é uma foto de representação do recipiente, para você identificá-lo depois. Fotografe de frente.'**
  String get recipienteFrente;

  /// No description provided for @recipienteDiagonalMini.
  ///
  /// In pt, this message translates to:
  /// **'Encaixe o recipiente no tracejado'**
  String get recipienteDiagonalMini;

  /// No description provided for @recipienteDiagonal.
  ///
  /// In pt, this message translates to:
  /// **'Ainda para identificação: incline o celular e mostre o recipiente na diagonal, se possível.'**
  String get recipienteDiagonal;

  /// No description provided for @recipienteCimaMini.
  ///
  /// In pt, this message translates to:
  /// **'Recipiente no centro, trena junto à borda'**
  String get recipienteCimaMini;

  /// No description provided for @recipienteCima.
  ///
  /// In pt, this message translates to:
  /// **'Agora é para medir. Coloque a trena ao lado do recipiente e fotografe de cima, com os números legíveis.'**
  String get recipienteCima;

  /// No description provided for @recipienteLado.
  ///
  /// In pt, this message translates to:
  /// **'Deixe a trena em pé ao lado do recipiente e fotografe na altura dele, para a IA medir a altura.'**
  String get recipienteLado;

  /// No description provided for @recipienteBalancaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Cheio de água, na balança'**
  String get recipienteBalancaTitulo;

  /// No description provided for @recipienteBalanca.
  ///
  /// In pt, this message translates to:
  /// **'Zere a balança com o recipiente vazio, encha de água e fotografe o visor mostrando o peso.'**
  String get recipienteBalanca;

  /// No description provided for @colherFrenteMini.
  ///
  /// In pt, this message translates to:
  /// **'Centralize a colher no tracejado'**
  String get colherFrenteMini;

  /// No description provided for @colherFrente.
  ///
  /// In pt, this message translates to:
  /// **'Esta é uma foto de representação da colher, para você identificá-la depois.'**
  String get colherFrente;

  /// No description provided for @colherDiagonalMini.
  ///
  /// In pt, this message translates to:
  /// **'Encaixe a colher no tracejado'**
  String get colherDiagonalMini;

  /// No description provided for @colherDiagonal.
  ///
  /// In pt, this message translates to:
  /// **'Ainda para identificação: incline o celular e mostre a colher na diagonal, se possível.'**
  String get colherDiagonal;

  /// No description provided for @colherCimaMini.
  ///
  /// In pt, this message translates to:
  /// **'Trena ao lado, do cabo à ponta'**
  String get colherCimaMini;

  /// No description provided for @colherCima.
  ///
  /// In pt, this message translates to:
  /// **'Agora é para medir. Coloque a trena ao lado da colher e fotografe de cima, com os números legíveis.'**
  String get colherCima;

  /// No description provided for @colherLadoMini.
  ///
  /// In pt, this message translates to:
  /// **'Colher na mesa, trena em pé ao lado'**
  String get colherLadoMini;

  /// No description provided for @colherLado.
  ///
  /// In pt, this message translates to:
  /// **'Deixe a trena em pé ao lado da colher e fotografe na altura dela, para a IA medir a profundidade.'**
  String get colherLado;

  /// No description provided for @colherBalancaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Cheia de água, na balança'**
  String get colherBalancaTitulo;

  /// No description provided for @colherBalanca.
  ///
  /// In pt, this message translates to:
  /// **'Zere a balança com a colher vazia, encha de água até a borda e fotografe o visor.'**
  String get colherBalanca;

  /// No description provided for @alimentoFotoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Foto do alimento'**
  String get alimentoFotoTitulo;

  /// No description provided for @alimentoFotoMini.
  ///
  /// In pt, this message translates to:
  /// **'Centralize o alimento no tracejado'**
  String get alimentoFotoMini;

  /// No description provided for @alimentoFoto.
  ///
  /// In pt, this message translates to:
  /// **'Foto de representação, para você identificar o alimento na lista.'**
  String get alimentoFoto;

  /// No description provided for @tabelaNutricional.
  ///
  /// In pt, this message translates to:
  /// **'Tabela nutricional'**
  String get tabelaNutricional;

  /// No description provided for @tabelaMini.
  ///
  /// In pt, this message translates to:
  /// **'Tabela inteira dentro do tracejado'**
  String get tabelaMini;

  /// No description provided for @tabelaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Fotografe a tabela nutricional de frente, sem reflexos, para a IA preencher os valores.'**
  String get tabelaTexto;

  /// No description provided for @porcaoCimaMini.
  ///
  /// In pt, this message translates to:
  /// **'Alimento no centro, trena junto à borda'**
  String get porcaoCimaMini;

  /// No description provided for @porcaoCima.
  ///
  /// In pt, this message translates to:
  /// **'Coloque a porção de referência com a trena ao lado e fotografe de cima.'**
  String get porcaoCima;

  /// No description provided for @porcaoLado.
  ///
  /// In pt, this message translates to:
  /// **'Deixe a trena em pé ao lado da porção e fotografe na altura dela.'**
  String get porcaoLado;

  /// No description provided for @pratoTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Seu prato e sua mão'**
  String get pratoTitulo;

  /// No description provided for @pratoMini.
  ///
  /// In pt, this message translates to:
  /// **'Prato no círculo, mão aberta ao lado'**
  String get pratoMini;

  /// No description provided for @pratoTexto.
  ///
  /// In pt, this message translates to:
  /// **'Fotografe o prato de cima, com a sua mão aberta ao lado, na mesma altura. Ela serve de referência de tamanho.'**
  String get pratoTexto;

  /// No description provided for @maquinaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Foto da máquina'**
  String get maquinaTitulo;

  /// No description provided for @maquinaMini.
  ///
  /// In pt, this message translates to:
  /// **'A máquina inteira dentro do tracejado'**
  String get maquinaMini;

  /// No description provided for @maquinaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Fotografe a máquina inteira, de frente ou na diagonal, para ela entrar no catálogo da sua academia.'**
  String get maquinaTexto;

  /// No description provided for @email.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @exemploEmail.
  ///
  /// In pt, this message translates to:
  /// **'exemplo@gmail.com'**
  String get exemploEmail;

  /// No description provided for @senha.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get senha;

  /// No description provided for @emailInvalido.
  ///
  /// In pt, this message translates to:
  /// **'Informe um e-mail válido.'**
  String get emailInvalido;

  /// No description provided for @senhaCurta.
  ///
  /// In pt, this message translates to:
  /// **'A senha precisa ter ao menos 4 caracteres.'**
  String get senhaCurta;

  /// No description provided for @informeSeuNome.
  ///
  /// In pt, this message translates to:
  /// **'Informe seu nome.'**
  String get informeSeuNome;

  /// No description provided for @senhasNaoConferem.
  ///
  /// In pt, this message translates to:
  /// **'As senhas não conferem.'**
  String get senhasNaoConferem;

  /// No description provided for @aceiteOsTermos.
  ///
  /// In pt, this message translates to:
  /// **'Leia e aceite os termos para criar a conta.'**
  String get aceiteOsTermos;

  /// No description provided for @criarConta.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get criarConta;

  /// No description provided for @seuNome.
  ///
  /// In pt, this message translates to:
  /// **'Seu nome'**
  String get seuNome;

  /// No description provided for @repitaSenha.
  ///
  /// In pt, this message translates to:
  /// **'Repita a senha'**
  String get repitaSenha;

  /// No description provided for @alterarSenha.
  ///
  /// In pt, this message translates to:
  /// **'Alterar senha'**
  String get alterarSenha;

  /// No description provided for @senhaAlterada.
  ///
  /// In pt, this message translates to:
  /// **'Senha alterada (simulação: nada é guardado).'**
  String get senhaAlterada;

  /// No description provided for @sairDaConta.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta'**
  String get sairDaConta;

  /// No description provided for @querSair.
  ///
  /// In pt, this message translates to:
  /// **'Quer mesmo sair? Seus dados continuam salvos neste aparelho.'**
  String get querSair;

  /// No description provided for @simSair.
  ///
  /// In pt, this message translates to:
  /// **'Sim, sair'**
  String get simSair;

  /// No description provided for @conectadoGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Conectado com o Google'**
  String get conectadoGoogle;

  /// No description provided for @duvidasOuSugestoes.
  ///
  /// In pt, this message translates to:
  /// **'Dúvidas ou sugestões'**
  String get duvidasOuSugestoes;

  /// No description provided for @reverTutorial.
  ///
  /// In pt, this message translates to:
  /// **'Rever tutorial'**
  String get reverTutorial;

  /// No description provided for @novaSenha.
  ///
  /// In pt, this message translates to:
  /// **'Nova senha'**
  String get novaSenha;

  /// No description provided for @repitaNovaSenha.
  ///
  /// In pt, this message translates to:
  /// **'Repita a nova senha'**
  String get repitaNovaSenha;

  /// No description provided for @esqueciSenha.
  ///
  /// In pt, this message translates to:
  /// **'Esqueci a senha'**
  String get esqueciSenha;

  /// No description provided for @recuperacaoSimulada.
  ///
  /// In pt, this message translates to:
  /// **'Pedido registrado. A recuperação ainda é simulada: nenhum e-mail foi enviado.'**
  String get recuperacaoSimulada;

  /// No description provided for @emailDaConta.
  ///
  /// In pt, this message translates to:
  /// **'E-mail da conta'**
  String get emailDaConta;

  /// No description provided for @enviarLink.
  ///
  /// In pt, this message translates to:
  /// **'Enviar link'**
  String get enviarLink;

  /// No description provided for @entrar.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get entrar;

  /// No description provided for @ou.
  ///
  /// In pt, this message translates to:
  /// **'ou'**
  String get ou;

  /// No description provided for @continuarGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com o Google'**
  String get continuarGoogle;

  /// No description provided for @termosDeUso.
  ///
  /// In pt, this message translates to:
  /// **'Termos de uso'**
  String get termosDeUso;

  /// No description provided for @liEAceito.
  ///
  /// In pt, this message translates to:
  /// **'Li e aceito'**
  String get liEAceito;

  /// No description provided for @liEAceitoOs.
  ///
  /// In pt, this message translates to:
  /// **'Li e aceito os '**
  String get liEAceitoOs;

  /// No description provided for @incluindoUsoDados.
  ///
  /// In pt, this message translates to:
  /// **', incluindo o uso dos meus dados e o envio de mensagens, fotos e áudios do chat à IA.'**
  String get incluindoUsoDados;

  /// No description provided for @semConexaoInternet.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com a internet.'**
  String get semConexaoInternet;

  /// No description provided for @poucoEspaco.
  ///
  /// In pt, this message translates to:
  /// **'Pouco espaço: libere pelo menos {minimo} MB (há {livre} MB).'**
  String poucoEspaco(int minimo, int livre);

  /// No description provided for @memoriaInsuficiente.
  ///
  /// In pt, this message translates to:
  /// **'Memória insuficiente: o app precisa de um aparelho com 2 GB de RAM ou mais.'**
  String get memoriaInsuficiente;

  /// No description provided for @verificandoAparelho.
  ///
  /// In pt, this message translates to:
  /// **'Verificando o aparelho...'**
  String get verificandoAparelho;

  /// No description provided for @tentarDeNovo.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get tentarDeNovo;

  /// No description provided for @entrarOffline.
  ///
  /// In pt, this message translates to:
  /// **'Entrar offline'**
  String get entrarOffline;

  /// No description provided for @suporteSaudacao.
  ///
  /// In pt, this message translates to:
  /// **'Oi! Mande sua dúvida ou sugestão por aqui.'**
  String get suporteSaudacao;

  /// No description provided for @suporteResposta.
  ///
  /// In pt, this message translates to:
  /// **'Anotado! O suporte ainda é simulado: a mensagem fica só neste aparelho.'**
  String get suporteResposta;

  /// No description provided for @guia1Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Primeiro: quem é você, monstro?'**
  String get guia1Titulo;

  /// No description provided for @guia1Texto.
  ///
  /// In pt, this message translates to:
  /// **'Em Config, no lado Conta, informe nome, idade, sexo, altura, peso atual, peso objetivo e a data da avaliação. É com isso que a dieta é calculada.'**
  String get guia1Texto;

  /// No description provided for @guia2Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Biotipo e meta'**
  String get guia2Titulo;

  /// No description provided for @guia2Texto.
  ///
  /// In pt, this message translates to:
  /// **'Em Config, no lado Dieta, vá até Referência diária. Escolha o objetivo (ganho de massa, perda de gordura ou customizada) e o seu tipo de corpo: ectomorfo, mesomorfo ou endomorfo. As calorias mudam na hora.'**
  String get guia2Texto;

  /// No description provided for @guia3Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Seus alimentos'**
  String get guia3Titulo;

  /// No description provided for @guia3Texto.
  ///
  /// In pt, this message translates to:
  /// **'Em Alimentos, toque em Novo alimento para cadastrar o que você come. Confira os valores antes de salvar. Para mudar um, toque nele e em Editar.'**
  String get guia3Texto;

  /// No description provided for @guia4Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Recipientes e colheres'**
  String get guia4Titulo;

  /// No description provided for @guia4Texto.
  ///
  /// In pt, this message translates to:
  /// **'Em Utensílios, cadastre seus potes, marmitas e colheres. Com eles dá para medir a comida em colheradas, sem balança toda hora.'**
  String get guia4Texto;

  /// No description provided for @guia5Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Treino, se você treina'**
  String get guia5Titulo;

  /// No description provided for @guia5Texto.
  ///
  /// In pt, this message translates to:
  /// **'Em Treino ficam seus exercícios por dia, com exemplos. Toque em Editar para ajustar e marque o que fizer. Não treina? Pode seguir em frente.'**
  String get guia5Texto;

  /// No description provided for @guia6Titulo.
  ///
  /// In pt, this message translates to:
  /// **'Refeições e eu, o Tonhão'**
  String get guia6Titulo;

  /// No description provided for @guia6Texto.
  ///
  /// In pt, this message translates to:
  /// **'Em Refeições, toque num alimento para mudar a quantidade, use Editar para montar e ordenar, e Concluir quando comer. Precisando, me chame no botão redondo: tiro dúvidas e ajusto o app com você. Bora!'**
  String get guia6Texto;

  /// No description provided for @pular.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get pular;

  /// No description provided for @comecar.
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get comecar;

  /// No description provided for @segureMicrofone.
  ///
  /// In pt, this message translates to:
  /// **'Segure o microfone para gravar.'**
  String get segureMicrofone;

  /// No description provided for @libereMicrofone.
  ///
  /// In pt, this message translates to:
  /// **'Libere o microfone para gravar áudio.'**
  String get libereMicrofone;

  /// No description provided for @naoGravou.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui gravar o áudio.'**
  String get naoGravou;

  /// No description provided for @limiteFotos.
  ///
  /// In pt, this message translates to:
  /// **'Dá para mandar até {limite} fotos de cada vez.'**
  String limiteFotos(int limite);

  /// No description provided for @enviarFotos.
  ///
  /// In pt, this message translates to:
  /// **'Enviar fotos'**
  String get enviarFotos;

  /// No description provided for @escolherDaGaleria.
  ///
  /// In pt, this message translates to:
  /// **'Escolher da galeria'**
  String get escolherDaGaleria;

  /// No description provided for @fiqueiComPrimeiras.
  ///
  /// In pt, this message translates to:
  /// **'Fiquei com as {limite} primeiras.'**
  String fiqueiComPrimeiras(int limite);

  /// No description provided for @naoAbriuFoto.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui abrir a foto.'**
  String get naoAbriuFoto;

  /// No description provided for @falaPensa.
  ///
  /// In pt, this message translates to:
  /// **'Hmm, deixa eu ver...'**
  String get falaPensa;

  /// No description provided for @falaFlex.
  ///
  /// In pt, this message translates to:
  /// **'ISSO, MONSTRO!'**
  String get falaFlex;

  /// No description provided for @falaNormal.
  ///
  /// In pt, this message translates to:
  /// **'Bora treinar a dieta!'**
  String get falaNormal;

  /// No description provided for @nivel.
  ///
  /// In pt, this message translates to:
  /// **'Nível {n}'**
  String nivel(int n);

  /// No description provided for @xpPorRefeicao.
  ///
  /// In pt, this message translates to:
  /// **'{xp}/100 XP · +10 por refeição concluída'**
  String xpPorRefeicao(int xp);

  /// No description provided for @pausarAudio.
  ///
  /// In pt, this message translates to:
  /// **'Pausar áudio'**
  String get pausarAudio;

  /// No description provided for @ouvirAudio.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir áudio'**
  String get ouvirAudio;

  /// No description provided for @naoTocouAudio.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui tocar esse áudio.'**
  String get naoTocouAudio;

  /// No description provided for @acaoProposta.
  ///
  /// In pt, this message translates to:
  /// **'AÇÃO PROPOSTA'**
  String get acaoProposta;

  /// No description provided for @verDetalhes.
  ///
  /// In pt, this message translates to:
  /// **'Ver detalhes'**
  String get verDetalhes;

  /// No description provided for @aplicar.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar'**
  String get aplicar;

  /// No description provided for @aplicado.
  ///
  /// In pt, this message translates to:
  /// **'Aplicado'**
  String get aplicado;

  /// No description provided for @voltarAtras.
  ///
  /// In pt, this message translates to:
  /// **'Voltar atrás'**
  String get voltarAtras;

  /// No description provided for @desfeitoStatus.
  ///
  /// In pt, this message translates to:
  /// **'Desfeito'**
  String get desfeitoStatus;

  /// No description provided for @naoAplicado.
  ///
  /// In pt, this message translates to:
  /// **'Não aplicado'**
  String get naoAplicado;

  /// No description provided for @cancelado.
  ///
  /// In pt, this message translates to:
  /// **'Cancelado'**
  String get cancelado;

  /// No description provided for @detalhesDaProposta.
  ///
  /// In pt, this message translates to:
  /// **'Detalhes da proposta'**
  String get detalhesDaProposta;

  /// No description provided for @removerFoto.
  ///
  /// In pt, this message translates to:
  /// **'Remover foto {n}'**
  String removerFoto(int n);

  /// No description provided for @enviarFoto.
  ///
  /// In pt, this message translates to:
  /// **'Enviar foto'**
  String get enviarFoto;

  /// No description provided for @legendaOpcional.
  ///
  /// In pt, this message translates to:
  /// **'Legenda (opcional)'**
  String get legendaOpcional;

  /// No description provided for @gravarAudio.
  ///
  /// In pt, this message translates to:
  /// **'Gravar áudio'**
  String get gravarAudio;

  /// No description provided for @arrasteCadeado.
  ///
  /// In pt, this message translates to:
  /// **'‹ arraste até o cadeado'**
  String get arrasteCadeado;

  /// No description provided for @limite10Minutos.
  ///
  /// In pt, this message translates to:
  /// **'Limite de 10 minutos'**
  String get limite10Minutos;

  /// No description provided for @pausado.
  ///
  /// In pt, this message translates to:
  /// **'Pausado'**
  String get pausado;

  /// No description provided for @gravando.
  ///
  /// In pt, this message translates to:
  /// **'Gravando'**
  String get gravando;

  /// No description provided for @descartarAudio.
  ///
  /// In pt, this message translates to:
  /// **'Descartar áudio'**
  String get descartarAudio;

  /// No description provided for @continuarGravacao.
  ///
  /// In pt, this message translates to:
  /// **'Continuar gravação'**
  String get continuarGravacao;

  /// No description provided for @pausarGravacao.
  ///
  /// In pt, this message translates to:
  /// **'Pausar gravação'**
  String get pausarGravacao;

  /// No description provided for @enviarAudio.
  ///
  /// In pt, this message translates to:
  /// **'Enviar áudio'**
  String get enviarAudio;

  /// No description provided for @naoAplicouMudanca.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui aplicar essa mudança.'**
  String get naoAplicouMudanca;

  /// No description provided for @tonhaoSaudacao.
  ///
  /// In pt, this message translates to:
  /// **'Fala, monstro! Sou o Tonhão. Me pergunta sobre sua dieta e seu treino, ou pede pra eu ajustar alguma coisa.'**
  String get tonhaoSaudacao;

  /// No description provided for @tonhaoPreparei.
  ///
  /// In pt, this message translates to:
  /// **'Preparei, é só confirmar aqui embaixo.'**
  String get tonhaoPreparei;

  /// No description provided for @tonhaoSemResposta.
  ///
  /// In pt, this message translates to:
  /// **'Me enrolei nessa, monstro. Pode pedir de um jeito mais direto?'**
  String get tonhaoSemResposta;

  /// No description provided for @tonhaoSemChave.
  ///
  /// In pt, this message translates to:
  /// **'Ainda estou sem cérebro: falta a chave do Gemini. Preencha GEMINI_API_KEY no arquivo .env e rode o app de novo.'**
  String get tonhaoSemChave;

  /// No description provided for @tonhaoChaveInvalida.
  ///
  /// In pt, this message translates to:
  /// **'A chave do Gemini foi recusada. Confira o valor no .env.'**
  String get tonhaoChaveInvalida;

  /// No description provided for @tonhaoLimite.
  ///
  /// In pt, this message translates to:
  /// **'Passei do limite de uso do Gemini. Espera um pouco e tenta de novo.'**
  String get tonhaoLimite;

  /// No description provided for @tonhaoSemConexao.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui falar com o Gemini. Confira a internet e tenta de novo.'**
  String get tonhaoSemConexao;

  /// No description provided for @tonhaoSobrecarregado.
  ///
  /// In pt, this message translates to:
  /// **'O Gemini está lotado agora, em todos os modelos que tentei. Espera um pouco e manda de novo.'**
  String get tonhaoSobrecarregado;

  /// No description provided for @tonhaoFalha.
  ///
  /// In pt, this message translates to:
  /// **'O Gemini não respondeu direito agora. Tenta de novo daqui a pouco.'**
  String get tonhaoFalha;

  /// No description provided for @tonhaoErroStatus.
  ///
  /// In pt, this message translates to:
  /// **'{mensagem} (erro {status})'**
  String tonhaoErroStatus(String mensagem, int status);

  /// No description provided for @tonhaoFeito.
  ///
  /// In pt, this message translates to:
  /// **'Feito, monstro!'**
  String get tonhaoFeito;

  /// No description provided for @tonhaoDesfeito.
  ///
  /// In pt, this message translates to:
  /// **'Voltei como estava antes.'**
  String get tonhaoDesfeito;

  /// No description provided for @tonhaoNaoDesfez.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui voltar: esses dados já mudaram de outro jeito.'**
  String get tonhaoNaoDesfez;

  /// No description provided for @sugestaoMeta.
  ///
  /// In pt, this message translates to:
  /// **'Quanto falta pra bater a meta?'**
  String get sugestaoMeta;

  /// No description provided for @sugestaoColheres.
  ///
  /// In pt, this message translates to:
  /// **'Quantas colheres de arroz no almoço?'**
  String get sugestaoColheres;

  /// No description provided for @sugestaoTreinei.
  ///
  /// In pt, this message translates to:
  /// **'Treinei e gastei 500 kcal'**
  String get sugestaoTreinei;

  /// No description provided for @sugestaoTroca.
  ///
  /// In pt, this message translates to:
  /// **'Troque o arroz do almoço por macarrão'**
  String get sugestaoTroca;

  /// No description provided for @sugestaoProximoTreino.
  ///
  /// In pt, this message translates to:
  /// **'Qual é o meu próximo treino?'**
  String get sugestaoProximoTreino;

  /// No description provided for @lembretePrimeiraTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Acorda, monstro! 💪'**
  String get lembretePrimeiraTitulo;

  /// No description provided for @lembretePrimeiraTexto.
  ///
  /// In pt, this message translates to:
  /// **'{refeicao} na mesa. Monstro em jejum não cresce, bora!'**
  String lembretePrimeiraTexto(String refeicao);

  /// No description provided for @lembreteUltimaTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Última do dia, monstro! 🌙'**
  String get lembreteUltimaTitulo;

  /// No description provided for @lembreteUltimaTexto.
  ///
  /// In pt, this message translates to:
  /// **'Fecha com chave de ouro: {refeicao}. Depois marca lá que eu quero ver.'**
  String lembreteUltimaTexto(String refeicao);

  /// No description provided for @lembreteBoraTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Bora comer, monstro! 🍗'**
  String get lembreteBoraTitulo;

  /// No description provided for @lembreteBoraTexto.
  ///
  /// In pt, this message translates to:
  /// **'Chegou a hora: {refeicao}. Sem furar a dieta, hein!'**
  String lembreteBoraTexto(String refeicao);

  /// No description provided for @lembreteShapeTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Olha o shape! 🔥'**
  String get lembreteShapeTitulo;

  /// No description provided for @lembreteShapeTexto.
  ///
  /// In pt, this message translates to:
  /// **'{refeicao} esperando por você. Marca como concluída que vale +10 XP.'**
  String lembreteShapeTexto(String refeicao);

  /// No description provided for @lembreteCobrarTitulo.
  ///
  /// In pt, this message translates to:
  /// **'Tonhão passando pra cobrar 👀'**
  String get lembreteCobrarTitulo;

  /// No description provided for @lembreteCobrarTexto.
  ///
  /// In pt, this message translates to:
  /// **'E aí, já bateu o prato? {refeicao} agora, sem desculpa!'**
  String lembreteCobrarTexto(String refeicao);

  /// No description provided for @canalLembretes.
  ///
  /// In pt, this message translates to:
  /// **'Horários das refeições'**
  String get canalLembretes;

  /// No description provided for @canalLembretesDescricao.
  ///
  /// In pt, this message translates to:
  /// **'O Tonhão avisa a hora de comer'**
  String get canalLembretesDescricao;

  /// No description provided for @mudancas.
  ///
  /// In pt, this message translates to:
  /// **'{n} mudanças'**
  String mudancas(int n);

  /// No description provided for @informeChave.
  ///
  /// In pt, this message translates to:
  /// **'Informe \"{chave}\".'**
  String informeChave(String chave);

  /// No description provided for @precisaSerNumero.
  ///
  /// In pt, this message translates to:
  /// **'\"{chave}\" precisa ser um número.'**
  String precisaSerNumero(String chave);

  /// No description provided for @deveFicarEntre.
  ///
  /// In pt, this message translates to:
  /// **'\"{chave}\" deve ficar entre {minimo} e {maximo}.'**
  String deveFicarEntre(String chave, String minimo, String maximo);

  /// No description provided for @naoAchei.
  ///
  /// In pt, this message translates to:
  /// **'Não achei {tipo} \"{busca}\". Existem: {opcoes}.'**
  String naoAchei(String tipo, String busca, String opcoes);

  /// No description provided for @maisDeUm.
  ///
  /// In pt, this message translates to:
  /// **'Há mais de um {tipo} parecido com \"{busca}\": {opcoes}.'**
  String maisDeUm(String tipo, String busca, String opcoes);

  /// No description provided for @tipoRefeicao.
  ///
  /// In pt, this message translates to:
  /// **'refeição'**
  String get tipoRefeicao;

  /// No description provided for @tipoAlimento.
  ///
  /// In pt, this message translates to:
  /// **'alimento'**
  String get tipoAlimento;

  /// No description provided for @tipoExercicio.
  ///
  /// In pt, this message translates to:
  /// **'exercício'**
  String get tipoExercicio;

  /// No description provided for @propostaAntiga.
  ///
  /// In pt, this message translates to:
  /// **'Essa proposta é antiga e não pode mais ser aplicada.'**
  String get propostaAntiga;

  /// No description provided for @naoPodeDesfazer.
  ///
  /// In pt, this message translates to:
  /// **'Essa mudança não pode ser desfeita.'**
  String get naoPodeDesfazer;

  /// No description provided for @registrarTreino.
  ///
  /// In pt, this message translates to:
  /// **'Registrar treino'**
  String get registrarTreino;

  /// No description provided for @metaVoltaAoNormal.
  ///
  /// In pt, this message translates to:
  /// **'A meta volta ao normal'**
  String get metaVoltaAoNormal;

  /// No description provided for @kcalDivididas.
  ///
  /// In pt, this message translates to:
  /// **'+{kcal} kcal divididas entre as refeições pendentes'**
  String kcalDivididas(int kcal);

  /// No description provided for @jaConcluida.
  ///
  /// In pt, this message translates to:
  /// **'{nome} já está concluída.'**
  String jaConcluida(String nome);

  /// No description provided for @naoConcluida.
  ///
  /// In pt, this message translates to:
  /// **'{nome} não está concluída.'**
  String naoConcluida(String nome);

  /// No description provided for @kcalPlanejadas.
  ///
  /// In pt, this message translates to:
  /// **'{kcal} kcal planejadas'**
  String kcalPlanejadas(int kcal);

  /// No description provided for @desfazerNome.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer {nome}'**
  String desfazerNome(String nome);

  /// No description provided for @voltaPendente.
  ///
  /// In pt, this message translates to:
  /// **'Volta a ficar pendente'**
  String get voltaPendente;

  /// No description provided for @nomeAte30.
  ///
  /// In pt, this message translates to:
  /// **'O nome pode ter até 30 letras.'**
  String get nomeAte30;

  /// No description provided for @novaRefeicaoNome.
  ///
  /// In pt, this message translates to:
  /// **'Nova refeição: {nome}'**
  String novaRefeicaoNome(String nome);

  /// No description provided for @unicaRefeicao.
  ///
  /// In pt, this message translates to:
  /// **'Não dá para excluir a única refeição.'**
  String get unicaRefeicao;

  /// No description provided for @outrasDividem.
  ///
  /// In pt, this message translates to:
  /// **'As outras refeições dividem a porcentagem dela'**
  String get outrasDividem;

  /// No description provided for @jaTem.
  ///
  /// In pt, this message translates to:
  /// **'{refeicao} já tem {alimento}.'**
  String jaTem(String refeicao, String alimento);

  /// No description provided for @naoTem.
  ///
  /// In pt, this message translates to:
  /// **'{refeicao} não tem {alimento}.'**
  String naoTem(String refeicao, String alimento);

  /// No description provided for @removerDe.
  ///
  /// In pt, this message translates to:
  /// **'Remover de {nome}'**
  String removerDe(String nome);

  /// No description provided for @trocarAlimentoEm.
  ///
  /// In pt, this message translates to:
  /// **'Trocar alimento em {nome}'**
  String trocarAlimentoEm(String nome);

  /// No description provided for @jaCadastrado.
  ///
  /// In pt, this message translates to:
  /// **'{nome} já está cadastrado.'**
  String jaCadastrado(String nome);

  /// No description provided for @unidadeInvalida.
  ///
  /// In pt, this message translates to:
  /// **'Unidade deve ser g, ml ou unidade.'**
  String get unidadeInvalida;

  /// No description provided for @cadastrarNome.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar {nome}'**
  String cadastrarNome(String nome);

  /// No description provided for @digaOQueMudar.
  ///
  /// In pt, this message translates to:
  /// **'Diga o que mudar na meta.'**
  String get digaOQueMudar;

  /// No description provided for @atualizarReferencia.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar a referência diária'**
  String get atualizarReferencia;

  /// No description provided for @registrarPeso.
  ///
  /// In pt, this message translates to:
  /// **'Registrar peso'**
  String get registrarPeso;

  /// No description provided for @pesoMeta.
  ///
  /// In pt, this message translates to:
  /// **'{antes} → {depois} kg · meta {resumo}'**
  String pesoMeta(String antes, String depois, String resumo);

  /// No description provided for @concluirExercicio.
  ///
  /// In pt, this message translates to:
  /// **'Concluir exercício'**
  String get concluirExercicio;

  /// No description provided for @desmarcarExercicio.
  ///
  /// In pt, this message translates to:
  /// **'Desmarcar exercício'**
  String get desmarcarExercicio;

  /// No description provided for @nomeOuRepeticaoLongos.
  ///
  /// In pt, this message translates to:
  /// **'Nome ou repetição longos demais.'**
  String get nomeOuRepeticaoLongos;

  /// No description provided for @treinoInexistente.
  ///
  /// In pt, this message translates to:
  /// **'Não existe treino {letra}. Há: {letras}.'**
  String treinoInexistente(String letra, String letras);

  /// No description provided for @removerExercicio.
  ///
  /// In pt, this message translates to:
  /// **'Remover exercício'**
  String get removerExercicio;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
