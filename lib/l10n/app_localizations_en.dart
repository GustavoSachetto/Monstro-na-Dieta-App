// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get salvar => 'Save';

  @override
  String get voltar => 'Back';

  @override
  String get fechar => 'Close';

  @override
  String get editar => 'Edit';

  @override
  String get pronto => 'Done';

  @override
  String get excluir => 'Delete';

  @override
  String get cancelar => 'Cancel';

  @override
  String get hoje => 'Today';

  @override
  String get ontem => 'Yesterday';

  @override
  String get proximo => 'Next';

  @override
  String get nome => 'Name';

  @override
  String get enviar => 'Send';

  @override
  String get escrevaMensagem => 'Write your message';

  @override
  String get semMedidas => 'No measurements';

  @override
  String get mostrarSenha => 'Show password';

  @override
  String get ocultarSenha => 'Hide password';

  @override
  String get carregando => 'Loading';

  @override
  String contagemDe(int atual, int total) {
    return '$atual of $total';
  }

  @override
  String get sobreOApp => 'About the app';

  @override
  String versao(String versao) {
    return 'Version $versao';
  }

  @override
  String get internetReconectada => 'Back online!';

  @override
  String get internetDesconectada => 'Internet disconnected.';

  @override
  String get menuTreino => 'Workout';

  @override
  String get menuUtensilios => 'Utensils';

  @override
  String get menuRefeicoes => 'Meals';

  @override
  String get menuAlimentos => 'Foods';

  @override
  String get menuConfig => 'Settings';

  @override
  String get falarComTonhao => 'Talk to Tonhão';

  @override
  String get tonhaoPrecisaInternet => 'Tonhão needs an internet connection.';

  @override
  String get configuracoes => 'Settings';

  @override
  String get dieta => 'Diet';

  @override
  String get conta => 'Account';

  @override
  String get idioma => 'Language';

  @override
  String get idade => 'Age';

  @override
  String get sexo => 'Sex';

  @override
  String get masculino => 'Male';

  @override
  String get feminino => 'Female';

  @override
  String get dataUltimaAvaliacao => 'Last assessment date';

  @override
  String get alturaCm => 'Height (cm)';

  @override
  String get pesoAtual => 'Current weight';

  @override
  String get pesoObjetivo => 'Target weight';

  @override
  String get calendarioLegenda =>
      'Dark green: completed · light green: partial';

  @override
  String diasCumpridos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days completed',
      one: '1 day completed',
    );
    return '$_temp0 this month';
  }

  @override
  String diasDeTreino(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n workout days',
      one: '1 workout day',
    );
    return '$_temp0 this month';
  }

  @override
  String get proteina => 'Protein';

  @override
  String get carboidrato => 'Carbs';

  @override
  String get gordura => 'Fat';

  @override
  String get calorias => 'Calories';

  @override
  String get referenciaDiaria => 'Daily reference';

  @override
  String get objetivo => 'Goal';

  @override
  String get biotipo => 'Body type';

  @override
  String get naoAlteraCustomizada => ' Does not change a custom target.';

  @override
  String get caloriasPorDia => 'Calories per day';

  @override
  String calculadoCom(String peso, String sexo) {
    return 'based on $peso kg · $sexo';
  }

  @override
  String get objetivoMassa => 'Muscle gain';

  @override
  String get objetivoGordura => 'Fat loss';

  @override
  String get objetivoCustom => 'Custom';

  @override
  String get biotipoEcto => 'Ectomorph';

  @override
  String get biotipoMeso => 'Mesomorph';

  @override
  String get biotipoEndo => 'Endomorph';

  @override
  String get dicaEcto =>
      'Lean, finds it hard to gain weight: +1 g/kg of carbs.';

  @override
  String get dicaMeso =>
      'Athletic, gains and loses weight easily: no adjustment.';

  @override
  String get dicaEndo => 'Stores fat easily: -0.5 g/kg of carbs.';

  @override
  String get treineiMalucao => 'Beast-mode workout';

  @override
  String kcalParaRepor(int kcal) {
    return '+$kcal kcal to eat back today · tap to adjust';
  }

  @override
  String get informeCaloriasGastas => 'enter the calories you burned';

  @override
  String get todasConcluidas =>
      'All of today\'s meals are already completed. To eat those calories back, add a new meal.';

  @override
  String get caloriasGastasHoje => 'Calories burned today (kcal)';

  @override
  String get reporNoDia => 'Add to today';

  @override
  String get valorEntre1e5000 => 'Enter a value between 1 and 5000.';

  @override
  String get removerTreinoHoje => 'Remove today\'s workout';

  @override
  String get refeicoes => 'Meals';

  @override
  String get novaRefeicao => 'New meal';

  @override
  String get porcentagemDaMetaDoDia => 'Percentage of the daily target';

  @override
  String adicionarEm(String nome) {
    return 'Add to $nome';
  }

  @override
  String get buscarAlimento => 'Search food';

  @override
  String get nenhumAlimentoEncontrado => 'No foods found.';

  @override
  String quantidadeEm(String unidade) {
    return 'Quantity ($unidade)';
  }

  @override
  String get salvarQuantidade => 'Save quantity';

  @override
  String get quantidadeInvalida => 'Enter a valid quantity.';

  @override
  String get voltarAoAutomatico => 'Back to automatic';

  @override
  String get semVolumeMedido =>
      'This food has no measured volume yet. Register it with the tape measure photos.';

  @override
  String get cadastreUmaColher => 'Register a spoon in Utensils.';

  @override
  String get colherRasa => 'Level spoon, approximate value.';

  @override
  String get pedirAoTonhao => 'Ask Tonhão';

  @override
  String perguntaColheres(String quantidade, String unidade, String alimento) {
    return 'How many spoons are $quantidade $unidade of $alimento?';
  }

  @override
  String get menosDeMeia => 'less than ½';

  @override
  String percentualDaMeta(int pct) {
    return '$pct% of target';
  }

  @override
  String extraTreino(int kcal) {
    return ' · +$kcal kcal workout';
  }

  @override
  String get concluida => 'Completed';

  @override
  String get concluir => 'Complete';

  @override
  String get excluirPergunta => 'Delete?';

  @override
  String get desfazerVoltarPlanejado => 'Undo and go back to the plan';

  @override
  String get comiFora => 'Ate out';

  @override
  String get adicionarAlimento => 'Add food';

  @override
  String subir(String nome) {
    return 'Move $nome up';
  }

  @override
  String descer(String nome) {
    return 'Move $nome down';
  }

  @override
  String get nenhumAlimentoEscolhido => 'No foods selected.';

  @override
  String get colAlimento => 'FOOD';

  @override
  String get colProteina => 'PROT';

  @override
  String get colCarbo => 'CARB';

  @override
  String get colGordura => 'FAT';

  @override
  String get colKcal => 'KCAL';

  @override
  String remover(String nome) {
    return 'Remove $nome';
  }

  @override
  String get total => 'Total';

  @override
  String get metaDoDia => 'Today\'s target';

  @override
  String metaTreino(int kcal) {
    return ' · +$kcal workout kcal';
  }

  @override
  String get detalhes => 'Details';

  @override
  String foraDeCasa(String nome) {
    return '$nome eating out';
  }

  @override
  String get estimandoPrato =>
      'Estimating the plate using your hand as a reference...';

  @override
  String get exemploPrato =>
      'POC example: these items are not read from your photo. Adjust the quantities.';

  @override
  String get pesoTotalPrato => 'Total plate weight (g)';

  @override
  String estimado(int peso) {
    return 'Estimated: $peso';
  }

  @override
  String get soAComida =>
      'Food only, without the plate, as on a pay-by-weight scale.';

  @override
  String menosItem(String nome) {
    return 'Less $nome';
  }

  @override
  String maisItem(String nome) {
    return 'More $nome';
  }

  @override
  String substituirRefeicao(String nome) {
    return 'Replace $nome';
  }

  @override
  String get pratoTutu => 'Mashed beans';

  @override
  String get pratoOvo => 'Fried egg';

  @override
  String get pratoCouve => 'Sautéed collard greens';

  @override
  String get pratoLinguica => 'Sausage';

  @override
  String get pratoCostelinha => 'Pork ribs';

  @override
  String get pratoTorresmo => 'Pork cracklings';

  @override
  String get pratoMandioca => 'Fried cassava';

  @override
  String get deNomeARefeicao => 'Give the meal a name.';

  @override
  String get refeicaoRepetida => 'A meal with this name already exists.';

  @override
  String get alimentos => 'Foods';

  @override
  String get novoAlimento => 'New food';

  @override
  String get editarAlimento => 'Edit food';

  @override
  String get unidadeUn => 'unit';

  @override
  String get preenchaAlimento =>
      'Fill in the name, quantity and nutrition values.';

  @override
  String get alimentoRepetido => 'A food with this name already exists.';

  @override
  String iaMediu(String c, String l, String a) {
    return 'AI measured: $c × $l × $a cm (made-up values in this POC).';
  }

  @override
  String get valoresRotulo =>
      'Label values: a fixed example in this POC, not read from your photo.';

  @override
  String get confiraValores =>
      'Check the values (without a label, fill them in by hand)';

  @override
  String get quantidadeReferencia => 'Reference quantity';

  @override
  String get unidadeDeMedida => 'Unit of measure';

  @override
  String get carboidratoG => 'Carbs (g)';

  @override
  String get gorduraG => 'Fat (g)';

  @override
  String get proteinaG => 'Protein (g)';

  @override
  String get caloriaKcal => 'Calories (kcal)';

  @override
  String get seloProteina => 'P';

  @override
  String get seloCarbo => 'C';

  @override
  String get seloGordura => 'F';

  @override
  String resumoMacros(int p, int c, int g) {
    return 'P $p g · C $c g · F $g g';
  }

  @override
  String get utensilios => 'Utensils';

  @override
  String get recipientes => 'Containers';

  @override
  String get colheres => 'Spoons';

  @override
  String get buscarColher => 'Search spoon';

  @override
  String get buscarRecipiente => 'Search container';

  @override
  String get novaColher => 'New spoon';

  @override
  String get novoRecipiente => 'New container';

  @override
  String get nadaEncontrado => 'Nothing found.';

  @override
  String gramasDeAgua(String g) {
    return '$g g of water';
  }

  @override
  String get editarColher => 'Edit spoon';

  @override
  String get editarRecipiente => 'Edit container';

  @override
  String get iaAnalisando => 'AI analyzing the photos...';

  @override
  String iaMediuBalanca(String c, String l, String a) {
    return 'AI measured: $c × $l × $a cm (made-up values in this POC). Scale reading: a fixed example, check it below.';
  }

  @override
  String get capacidadeMl => 'Capacity (ml)';

  @override
  String get pesoDaAgua => 'Water weight on the scale (g)';

  @override
  String get comprimentoCm => 'Length (cm)';

  @override
  String get larguraCm => 'Width (cm)';

  @override
  String get deUmNome => 'Give it a name';

  @override
  String get informeNomeCapacidade => 'Enter the name and capacity.';

  @override
  String get treino => 'Workout';

  @override
  String get meuTreino => 'My workout';

  @override
  String get maquinas => 'Machines';

  @override
  String get novaMaquina => 'New machine';

  @override
  String get fotografarMaquina => 'Photograph machine';

  @override
  String get nenhumaMaquina => 'No machines in the catalog.';

  @override
  String modeloAjustar(String letras) {
    return 'Workout split: $letras · Adjust';
  }

  @override
  String treinoLetra(String letra) {
    return 'Workout $letra';
  }

  @override
  String feitosDe(int feitos, int total) {
    return '$feitos of $total completed';
  }

  @override
  String get toqueEditar => 'Tap Edit to add.';

  @override
  String get adicionarExercicio => 'Add exercise';

  @override
  String excluirNome(String nome) {
    return 'Delete $nome';
  }

  @override
  String concluirNome(String nome) {
    return 'Complete $nome';
  }

  @override
  String get novoExercicio => 'New exercise';

  @override
  String get exercicio => 'Exercise';

  @override
  String get repeticao => 'Reps';

  @override
  String get preenchaExercicio => 'Fill in the exercise and the reps.';

  @override
  String get modeloDeTreino => 'Workout split';

  @override
  String get toqueNaLetra => 'Tap a letter to move the muscle group.';

  @override
  String get cadastreMaquinas =>
      'Register machines in the Machines tab to split your workout.';

  @override
  String get substituirTreino => 'Replace the current workout? Tap again';

  @override
  String get separarTreino => 'Split my workout';

  @override
  String get queMaquina => 'Which machine is this?';

  @override
  String get exemploMaquina =>
      'POC example: the suggested name does not come from the photo. Confirm it or pick another.';

  @override
  String get grupoMuscular => 'Muscle group';

  @override
  String get adicionarAoCatalogo => 'Add to catalog';

  @override
  String get deNomeAMaquina => 'Give the machine a name.';

  @override
  String get maquinaRepetida => 'This machine is already in the catalog.';

  @override
  String get grupoPeito => 'Chest';

  @override
  String get grupoCostas => 'Back';

  @override
  String get grupoPernas => 'Legs';

  @override
  String get grupoOmbro => 'Shoulders';

  @override
  String get grupoBiceps => 'Biceps';

  @override
  String get grupoTriceps => 'Triceps';

  @override
  String get grupoAbdomen => 'Abs';

  @override
  String get naoAbriuCamera => 'Could not open the camera. Use the gallery.';

  @override
  String passoDe(int atual, int total) {
    return 'Step $atual of $total';
  }

  @override
  String get vamosLa => 'Let\'s go';

  @override
  String get usarDaGaleria => 'Use from gallery';

  @override
  String get cadastrarSemFoto => 'Register without photo';

  @override
  String get ficouBoa => 'Looks good?';

  @override
  String get tirarOutra => 'Retake';

  @override
  String get usarFoto => 'Use photo';

  @override
  String get tirarFoto => 'Take photo';

  @override
  String get pularFoto => 'Skip this photo';

  @override
  String get naoTemRotulo => 'No label';

  @override
  String get naoPrecisoMedir => 'I don\'t need to measure';

  @override
  String get fotoDeFrente => 'Front photo';

  @override
  String get fotoNaDiagonal => 'Angled photo';

  @override
  String get deCimaComTrena => 'From above, with the tape measure';

  @override
  String get deLadoTrenaEmPe => 'From the side, tape measure upright';

  @override
  String get baseNaMesa => 'Base on the table, tape measure upright beside it';

  @override
  String get numeroNoTracejado => 'Scale reading inside the dashed guide';

  @override
  String get recipienteFrenteMini => 'Center the container in the dashed guide';

  @override
  String get recipienteFrente =>
      'This is a reference photo of the container so you can recognize it later. Shoot it from the front.';

  @override
  String get recipienteDiagonalMini => 'Fit the container in the dashed guide';

  @override
  String get recipienteDiagonal =>
      'Still for identification: tilt your phone and show the container at an angle, if possible.';

  @override
  String get recipienteCimaMini =>
      'Container in the center, tape measure along the edge';

  @override
  String get recipienteCima =>
      'Now we measure. Put the tape measure beside the container and shoot from above, with readable numbers.';

  @override
  String get recipienteLado =>
      'Stand the tape measure beside the container and shoot at its level so the AI can measure the height.';

  @override
  String get recipienteBalancaTitulo => 'Full of water, on the scale';

  @override
  String get recipienteBalanca =>
      'Zero the scale with the empty container, fill it with water and shoot the display showing the weight.';

  @override
  String get colherFrenteMini => 'Center the spoon in the dashed guide';

  @override
  String get colherFrente =>
      'This is a reference photo of the spoon so you can recognize it later.';

  @override
  String get colherDiagonalMini => 'Fit the spoon in the dashed guide';

  @override
  String get colherDiagonal =>
      'Still for identification: tilt your phone and show the spoon at an angle, if possible.';

  @override
  String get colherCimaMini => 'Tape measure alongside, handle to tip';

  @override
  String get colherCima =>
      'Now we measure. Put the tape measure beside the spoon and shoot from above, with readable numbers.';

  @override
  String get colherLadoMini =>
      'Spoon on the table, tape measure upright beside it';

  @override
  String get colherLado =>
      'Stand the tape measure beside the spoon and shoot at its level so the AI can measure the depth.';

  @override
  String get colherBalancaTitulo => 'Full of water, on the scale';

  @override
  String get colherBalanca =>
      'Zero the scale with the empty spoon, fill it with water to the brim and shoot the display.';

  @override
  String get alimentoFotoTitulo => 'Food photo';

  @override
  String get alimentoFotoMini => 'Center the food in the dashed guide';

  @override
  String get alimentoFoto =>
      'A reference photo so you can recognize the food in the list.';

  @override
  String get tabelaNutricional => 'Nutrition facts';

  @override
  String get tabelaMini => 'Whole table inside the dashed guide';

  @override
  String get tabelaTexto =>
      'Shoot the nutrition facts straight on, without glare, so the AI can fill in the values.';

  @override
  String get porcaoCimaMini =>
      'Food in the center, tape measure along the edge';

  @override
  String get porcaoCima =>
      'Place the reference portion with the tape measure beside it and shoot from above.';

  @override
  String get porcaoLado =>
      'Stand the tape measure beside the portion and shoot at its level.';

  @override
  String get pratoTitulo => 'Your plate and your hand';

  @override
  String get pratoMini => 'Plate in the circle, open hand beside it';

  @override
  String get pratoTexto =>
      'Shoot the plate from above, with your open hand beside it at the same height. It works as a size reference.';

  @override
  String get maquinaTitulo => 'Machine photo';

  @override
  String get maquinaMini => 'The whole machine inside the dashed guide';

  @override
  String get maquinaTexto =>
      'Shoot the whole machine, from the front or at an angle, to add it to your gym\'s catalog.';

  @override
  String get email => 'Email';

  @override
  String get exemploEmail => 'example@gmail.com';

  @override
  String get senha => 'Password';

  @override
  String get emailInvalido => 'Enter a valid email.';

  @override
  String get senhaCurta => 'The password needs at least 4 characters.';

  @override
  String get informeSeuNome => 'Enter your name.';

  @override
  String get senhasNaoConferem => 'The passwords don\'t match.';

  @override
  String get aceiteOsTermos =>
      'Read and accept the terms to create the account.';

  @override
  String get criarConta => 'Create account';

  @override
  String get seuNome => 'Your name';

  @override
  String get repitaSenha => 'Repeat the password';

  @override
  String get alterarSenha => 'Change password';

  @override
  String get senhaAlterada =>
      'Password changed (simulation: nothing is stored).';

  @override
  String get sairDaConta => 'Sign out';

  @override
  String get querSair =>
      'Do you really want to sign out? Your data stays saved on this device.';

  @override
  String get simSair => 'Yes, sign out';

  @override
  String get conectadoGoogle => 'Signed in with Google';

  @override
  String get duvidasOuSugestoes => 'Questions or suggestions';

  @override
  String get reverTutorial => 'Replay tutorial';

  @override
  String get novaSenha => 'New password';

  @override
  String get repitaNovaSenha => 'Repeat the new password';

  @override
  String get esqueciSenha => 'Forgot password';

  @override
  String get recuperacaoSimulada =>
      'Request recorded. Recovery is still simulated: no email was sent.';

  @override
  String get emailDaConta => 'Account email';

  @override
  String get enviarLink => 'Send link';

  @override
  String get entrar => 'Sign in';

  @override
  String get ou => 'or';

  @override
  String get continuarGoogle => 'Continue with Google';

  @override
  String get termosDeUso => 'Terms of use';

  @override
  String get liEAceito => 'I have read and accept';

  @override
  String get liEAceitoOs => 'I have read and accept the ';

  @override
  String get incluindoUsoDados =>
      ', including the use of my data and sending chat messages, photos and audio to the AI.';

  @override
  String get semConexaoInternet => 'No internet connection.';

  @override
  String poucoEspaco(int minimo, int livre) {
    return 'Low storage: free up at least $minimo MB ($livre MB available).';
  }

  @override
  String get memoriaInsuficiente =>
      'Not enough memory: the app needs a device with 2 GB of RAM or more.';

  @override
  String get verificandoAparelho => 'Checking your device...';

  @override
  String get tentarDeNovo => 'Try again';

  @override
  String get entrarOffline => 'Continue offline';

  @override
  String get suporteSaudacao => 'Hi! Send your question or suggestion here.';

  @override
  String get suporteResposta =>
      'Noted! Support is still simulated: the message stays only on this device.';

  @override
  String get guia1Titulo => 'First: who are you, beast?';

  @override
  String get guia1Texto =>
      'In Settings, on the Account side, enter your name, age, sex, height, current weight, target weight and assessment date. Your diet is calculated from these.';

  @override
  String get guia2Titulo => 'Body type and goal';

  @override
  String get guia2Texto =>
      'In Settings, on the Diet side, go to Daily reference. Choose your goal (muscle gain, fat loss or custom) and body type: ectomorph, mesomorph or endomorph. Calories update instantly.';

  @override
  String get guia3Titulo => 'Your foods';

  @override
  String get guia3Texto =>
      'In Foods, tap New food to register what you eat. Check the values before saving. To change one, tap it and then Edit.';

  @override
  String get guia4Titulo => 'Containers and spoons';

  @override
  String get guia4Texto =>
      'In Utensils, register your jars, lunch boxes and spoons. With them you can measure food in spoonfuls, no scale every time.';

  @override
  String get guia5Titulo => 'Workout, if you train';

  @override
  String get guia5Texto =>
      'Workout holds your exercises for each day, with examples. Tap Edit to adjust and check off what you do. Don\'t train? Just move on.';

  @override
  String get guia6Titulo => 'Meals and me, Tonhão';

  @override
  String get guia6Texto =>
      'In Meals, tap a food to change its quantity, use Edit to build and reorder, and Complete once you eat. Need help? Call me with the round button: I answer questions and adjust the app with you. Let\'s go!';

  @override
  String get pular => 'Skip';

  @override
  String get comecar => 'Start';

  @override
  String get segureMicrofone => 'Hold the microphone to record.';

  @override
  String get libereMicrofone => 'Allow microphone access to record audio.';

  @override
  String get naoGravou => 'I couldn\'t record the audio.';

  @override
  String limiteFotos(int limite) {
    return 'You can send up to $limite photos at a time.';
  }

  @override
  String get enviarFotos => 'Send photos';

  @override
  String get escolherDaGaleria => 'Choose from gallery';

  @override
  String fiqueiComPrimeiras(int limite) {
    return 'I kept the first $limite.';
  }

  @override
  String get naoAbriuFoto => 'I couldn\'t open the photo.';

  @override
  String get falaPensa => 'Hmm, let me see...';

  @override
  String get falaFlex => 'THAT\'S IT, BEAST!';

  @override
  String get falaNormal => 'Let\'s train that diet!';

  @override
  String nivel(int n) {
    return 'Level $n';
  }

  @override
  String xpPorRefeicao(int xp) {
    return '$xp/100 XP · +10 per completed meal';
  }

  @override
  String get pausarAudio => 'Pause audio';

  @override
  String get ouvirAudio => 'Play audio';

  @override
  String get naoTocouAudio => 'I couldn\'t play this audio.';

  @override
  String get acaoProposta => 'PROPOSED ACTION';

  @override
  String get verDetalhes => 'View details';

  @override
  String get aplicar => 'Apply';

  @override
  String get aplicado => 'Applied';

  @override
  String get voltarAtras => 'Revert';

  @override
  String get desfeitoStatus => 'Reverted';

  @override
  String get naoAplicado => 'Not applied';

  @override
  String get cancelado => 'Cancelled';

  @override
  String get detalhesDaProposta => 'Proposal details';

  @override
  String removerFoto(int n) {
    return 'Remove photo $n';
  }

  @override
  String get enviarFoto => 'Send photo';

  @override
  String get legendaOpcional => 'Caption (optional)';

  @override
  String get gravarAudio => 'Record audio';

  @override
  String get arrasteCadeado => '‹ slide to the lock';

  @override
  String get limite10Minutos => '10-minute limit';

  @override
  String get pausado => 'Paused';

  @override
  String get gravando => 'Recording';

  @override
  String get descartarAudio => 'Discard audio';

  @override
  String get continuarGravacao => 'Resume recording';

  @override
  String get pausarGravacao => 'Pause recording';

  @override
  String get enviarAudio => 'Send audio';

  @override
  String get naoAplicouMudanca => 'I couldn\'t apply this change.';

  @override
  String get tonhaoSaudacao =>
      'Hey, beast! I\'m Tonhão. Ask me about your diet and workout, or ask me to adjust something.';

  @override
  String get tonhaoPreparei => 'It\'s ready, just confirm below.';

  @override
  String get tonhaoSemResposta =>
      'I got tangled up on that one, beast. Can you ask more directly?';

  @override
  String get tonhaoSemChave =>
      'I don\'t have a brain yet: the Gemini key is missing. Set GEMINI_API_KEY in the .env file and run the app again.';

  @override
  String get tonhaoChaveInvalida =>
      'The Gemini key was rejected. Check the value in .env.';

  @override
  String get tonhaoLimite =>
      'I hit the Gemini usage limit. Wait a bit and try again.';

  @override
  String get tonhaoSemConexao =>
      'I couldn\'t reach Gemini. Check your internet and try again.';

  @override
  String get tonhaoSobrecarregado =>
      'Gemini is overloaded right now on every model I tried. Wait a bit and send it again.';

  @override
  String get tonhaoFalha =>
      'Gemini didn\'t respond properly just now. Try again shortly.';

  @override
  String tonhaoErroStatus(String mensagem, int status) {
    return '$mensagem (error $status)';
  }

  @override
  String get tonhaoFeito => 'Done, beast!';

  @override
  String get tonhaoDesfeito => 'I put it back the way it was.';

  @override
  String get tonhaoNaoDesfez =>
      'I couldn\'t revert: this data has since changed in another way.';

  @override
  String get sugestaoMeta => 'How much is left to hit today\'s target?';

  @override
  String get sugestaoColheres => 'How many spoons of rice at lunch?';

  @override
  String get sugestaoTreinei => 'I trained and burned 500 kcal';

  @override
  String get sugestaoTroca => 'Swap the rice at lunch for pasta';

  @override
  String get sugestaoProximoTreino => 'What\'s my next workout?';

  @override
  String get lembretePrimeiraTitulo => 'Wake up, beast! 💪';

  @override
  String lembretePrimeiraTexto(String refeicao) {
    return '$refeicao is served. A fasting beast doesn\'t grow, let\'s go!';
  }

  @override
  String get lembreteUltimaTitulo => 'Last one of the day, beast! 🌙';

  @override
  String lembreteUltimaTexto(String refeicao) {
    return 'Finish strong: $refeicao. Then check it off, I want to see.';
  }

  @override
  String get lembreteBoraTitulo => 'Let\'s eat, beast! 🍗';

  @override
  String lembreteBoraTexto(String refeicao) {
    return 'It\'s time: $refeicao. No skipping the diet!';
  }

  @override
  String get lembreteShapeTitulo => 'Think of the gains! 🔥';

  @override
  String lembreteShapeTexto(String refeicao) {
    return '$refeicao is waiting for you. Mark it completed for +10 XP.';
  }

  @override
  String get lembreteCobrarTitulo => 'Tonhão checking in 👀';

  @override
  String lembreteCobrarTexto(String refeicao) {
    return 'So, cleaned your plate yet? $refeicao now, no excuses!';
  }

  @override
  String get canalLembretes => 'Meal times';

  @override
  String get canalLembretesDescricao =>
      'Tonhão tells you when it\'s time to eat';

  @override
  String mudancas(int n) {
    return '$n changes';
  }

  @override
  String informeChave(String chave) {
    return 'Provide \"$chave\".';
  }

  @override
  String precisaSerNumero(String chave) {
    return '\"$chave\" must be a number.';
  }

  @override
  String deveFicarEntre(String chave, String minimo, String maximo) {
    return '\"$chave\" must be between $minimo and $maximo.';
  }

  @override
  String naoAchei(String tipo, String busca, String opcoes) {
    return 'I couldn\'t find $tipo \"$busca\". Available: $opcoes.';
  }

  @override
  String maisDeUm(String tipo, String busca, String opcoes) {
    return 'There is more than one $tipo similar to \"$busca\": $opcoes.';
  }

  @override
  String get tipoRefeicao => 'meal';

  @override
  String get tipoAlimento => 'food';

  @override
  String get tipoExercicio => 'exercise';

  @override
  String get propostaAntiga =>
      'This proposal is old and can no longer be applied.';

  @override
  String get naoPodeDesfazer => 'This change cannot be undone.';

  @override
  String get registrarTreino => 'Log workout';

  @override
  String get metaVoltaAoNormal => 'The target goes back to normal';

  @override
  String kcalDivididas(int kcal) {
    return '+$kcal kcal split among the pending meals';
  }

  @override
  String jaConcluida(String nome) {
    return '$nome is already completed.';
  }

  @override
  String naoConcluida(String nome) {
    return '$nome is not completed.';
  }

  @override
  String kcalPlanejadas(int kcal) {
    return '$kcal kcal planned';
  }

  @override
  String desfazerNome(String nome) {
    return 'Undo $nome';
  }

  @override
  String get voltaPendente => 'Goes back to pending';

  @override
  String get nomeAte30 => 'The name can have up to 30 characters.';

  @override
  String novaRefeicaoNome(String nome) {
    return 'New meal: $nome';
  }

  @override
  String get unicaRefeicao => 'You can\'t delete the only meal.';

  @override
  String get outrasDividem => 'The other meals share its percentage';

  @override
  String jaTem(String refeicao, String alimento) {
    return '$refeicao already has $alimento.';
  }

  @override
  String naoTem(String refeicao, String alimento) {
    return '$refeicao doesn\'t have $alimento.';
  }

  @override
  String removerDe(String nome) {
    return 'Remove from $nome';
  }

  @override
  String trocarAlimentoEm(String nome) {
    return 'Swap food in $nome';
  }

  @override
  String jaCadastrado(String nome) {
    return '$nome is already registered.';
  }

  @override
  String get unidadeInvalida => 'The unit must be g, ml or unit.';

  @override
  String cadastrarNome(String nome) {
    return 'Register $nome';
  }

  @override
  String get digaOQueMudar => 'Say what to change in the target.';

  @override
  String get atualizarReferencia => 'Update the daily reference';

  @override
  String get registrarPeso => 'Log weight';

  @override
  String pesoMeta(String antes, String depois, String resumo) {
    return '$antes → $depois kg · target $resumo';
  }

  @override
  String get concluirExercicio => 'Complete exercise';

  @override
  String get desmarcarExercicio => 'Uncheck exercise';

  @override
  String get nomeOuRepeticaoLongos => 'Name or reps are too long.';

  @override
  String treinoInexistente(String letra, String letras) {
    return 'There is no workout $letra. Available: $letras.';
  }

  @override
  String get removerExercicio => 'Remove exercise';
}
