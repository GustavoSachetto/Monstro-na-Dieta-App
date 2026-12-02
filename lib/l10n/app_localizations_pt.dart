// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get salvar => 'Salvar';

  @override
  String get voltar => 'Voltar';

  @override
  String get fechar => 'Fechar';

  @override
  String get editar => 'Editar';

  @override
  String get pronto => 'Pronto';

  @override
  String get excluir => 'Excluir';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get hoje => 'Hoje';

  @override
  String get ontem => 'Ontem';

  @override
  String get proximo => 'Próximo';

  @override
  String get nome => 'Nome';

  @override
  String get enviar => 'Enviar';

  @override
  String get escrevaMensagem => 'Escreva sua mensagem';

  @override
  String get semMedidas => 'Sem medidas';

  @override
  String get mostrarSenha => 'Mostrar senha';

  @override
  String get ocultarSenha => 'Ocultar senha';

  @override
  String get carregando => 'Carregando';

  @override
  String contagemDe(int atual, int total) {
    return '$atual de $total';
  }

  @override
  String get sobreOApp => 'Sobre o app';

  @override
  String versao(String versao) {
    return 'Versão $versao';
  }

  @override
  String get internetReconectada => 'Internet reconectada!';

  @override
  String get internetDesconectada => 'Internet desconectada.';

  @override
  String get menuTreino => 'Treino';

  @override
  String get menuUtensilios => 'Utensílios';

  @override
  String get menuRefeicoes => 'Refeições';

  @override
  String get menuAlimentos => 'Alimentos';

  @override
  String get menuConfig => 'Config';

  @override
  String get falarComTonhao => 'Falar com o Tonhão';

  @override
  String get tonhaoPrecisaInternet => 'O Tonhão precisa de internet.';

  @override
  String get configuracoes => 'Configurações';

  @override
  String get dieta => 'Dieta';

  @override
  String get conta => 'Conta';

  @override
  String get idioma => 'Idioma';

  @override
  String get idade => 'Idade';

  @override
  String get sexo => 'Sexo';

  @override
  String get masculino => 'Masculino';

  @override
  String get feminino => 'Feminino';

  @override
  String get dataUltimaAvaliacao => 'Data da última avaliação';

  @override
  String get alturaCm => 'Altura (cm)';

  @override
  String get pesoAtual => 'Peso atual';

  @override
  String get pesoObjetivo => 'Peso objetivo';

  @override
  String get calendarioLegenda =>
      'Verde forte: cumprido · verde claro: parcial';

  @override
  String diasCumpridos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias cumpridos',
      one: '1 dia cumprido',
    );
    return '$_temp0 no mês';
  }

  @override
  String diasDeTreino(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias de treino',
      one: '1 dia de treino',
    );
    return '$_temp0 no mês';
  }

  @override
  String get proteina => 'Proteína';

  @override
  String get carboidrato => 'Carboidrato';

  @override
  String get gordura => 'Gordura';

  @override
  String get calorias => 'Calorias';

  @override
  String get referenciaDiaria => 'Referência diária';

  @override
  String get objetivo => 'Objetivo';

  @override
  String get biotipo => 'Biotipo';

  @override
  String get naoAlteraCustomizada => ' Não altera a meta customizada.';

  @override
  String get caloriasPorDia => 'Calorias por dia';

  @override
  String calculadoCom(String peso, String sexo) {
    return 'calculado com $peso kg · $sexo';
  }

  @override
  String get objetivoMassa => 'Ganho de massa';

  @override
  String get objetivoGordura => 'Perda de gordura';

  @override
  String get objetivoCustom => 'Customizada';

  @override
  String get biotipoEcto => 'Ectomorfo';

  @override
  String get biotipoMeso => 'Mesomorfo';

  @override
  String get biotipoEndo => 'Endomorfo';

  @override
  String get dicaEcto =>
      'Magro, com dificuldade de ganhar peso: +1 g/kg de carboidrato.';

  @override
  String get dicaMeso =>
      'Atlético, ganha e perde peso com facilidade: sem ajuste.';

  @override
  String get dicaEndo =>
      'Acumula gordura com facilidade: -0,5 g/kg de carboidrato.';

  @override
  String get treineiMalucao => 'Treinei malucão';

  @override
  String kcalParaRepor(int kcal) {
    return '+$kcal kcal para repor hoje · toque para ajustar';
  }

  @override
  String get informeCaloriasGastas => 'informe as calorias gastas';

  @override
  String get todasConcluidas =>
      'Todas as refeições de hoje já foram concluídas. Para repor, adicione uma nova refeição.';

  @override
  String get caloriasGastasHoje => 'Calorias gastas hoje (kcal)';

  @override
  String get reporNoDia => 'Repor no dia';

  @override
  String get valorEntre1e5000 => 'Informe um valor entre 1 e 5000.';

  @override
  String get removerTreinoHoje => 'Remover treino de hoje';

  @override
  String get refeicoes => 'Refeições';

  @override
  String get novaRefeicao => 'Nova refeição';

  @override
  String get porcentagemDaMetaDoDia => 'Porcentagem da meta do dia';

  @override
  String adicionarEm(String nome) {
    return 'Adicionar em $nome';
  }

  @override
  String get buscarAlimento => 'Buscar alimento';

  @override
  String get nenhumAlimentoEncontrado => 'Nenhum alimento encontrado.';

  @override
  String quantidadeEm(String unidade) {
    return 'Quantidade ($unidade)';
  }

  @override
  String get salvarQuantidade => 'Salvar quantidade';

  @override
  String get quantidadeInvalida => 'Informe uma quantidade válida.';

  @override
  String get voltarAoAutomatico => 'Voltar ao automático';

  @override
  String get semVolumeMedido =>
      'Esse alimento ainda não tem volume medido. Cadastre-o com as fotos com a trena.';

  @override
  String get cadastreUmaColher => 'Cadastre uma colher em Utensílios.';

  @override
  String get colherRasa => 'Colher rasa, valor aproximado.';

  @override
  String get pedirAoTonhao => 'Pedir ao Tonhão';

  @override
  String perguntaColheres(String quantidade, String unidade, String alimento) {
    return 'Quantas colheres são $quantidade $unidade de $alimento?';
  }

  @override
  String get menosDeMeia => 'menos de ½';

  @override
  String percentualDaMeta(int pct) {
    return '$pct% da meta';
  }

  @override
  String extraTreino(int kcal) {
    return ' · +$kcal kcal treino';
  }

  @override
  String get concluida => 'Concluída';

  @override
  String get concluir => 'Concluir';

  @override
  String get excluirPergunta => 'Excluir?';

  @override
  String get desfazerVoltarPlanejado => 'Desfazer e voltar ao planejado';

  @override
  String get comiFora => 'Comi fora';

  @override
  String get adicionarAlimento => 'Adicionar alimento';

  @override
  String subir(String nome) {
    return 'Subir $nome';
  }

  @override
  String descer(String nome) {
    return 'Descer $nome';
  }

  @override
  String get nenhumAlimentoEscolhido => 'Nenhum alimento escolhido.';

  @override
  String get colAlimento => 'ALIMENTO';

  @override
  String get colProteina => 'PROT';

  @override
  String get colCarbo => 'CARB';

  @override
  String get colGordura => 'GORD';

  @override
  String get colKcal => 'KCAL';

  @override
  String remover(String nome) {
    return 'Remover $nome';
  }

  @override
  String get total => 'Total';

  @override
  String get metaDoDia => 'Meta do dia';

  @override
  String metaTreino(int kcal) {
    return ' · +$kcal kcal de treino';
  }

  @override
  String get detalhes => 'Detalhes';

  @override
  String foraDeCasa(String nome) {
    return '$nome fora de casa';
  }

  @override
  String get estimandoPrato =>
      'Estimando o prato usando sua mão como referência...';

  @override
  String get exemploPrato =>
      'Exemplo da POC: estes itens não são lidos da sua foto. Ajuste as quantidades.';

  @override
  String get pesoTotalPrato => 'Peso total do prato (g)';

  @override
  String estimado(int peso) {
    return 'Estimado: $peso';
  }

  @override
  String get soAComida =>
      'Só a comida, sem o prato, como na balança do por quilo.';

  @override
  String menosItem(String nome) {
    return 'Menos $nome';
  }

  @override
  String maisItem(String nome) {
    return 'Mais $nome';
  }

  @override
  String substituirRefeicao(String nome) {
    return 'Substituir $nome';
  }

  @override
  String get pratoTutu => 'Tutu de feijão';

  @override
  String get pratoOvo => 'Ovo frito';

  @override
  String get pratoCouve => 'Couve refogada';

  @override
  String get pratoLinguica => 'Linguiça';

  @override
  String get pratoCostelinha => 'Costelinha';

  @override
  String get pratoTorresmo => 'Torresmo';

  @override
  String get pratoMandioca => 'Mandioca frita';

  @override
  String get deNomeARefeicao => 'Dê um nome à refeição.';

  @override
  String get refeicaoRepetida => 'Já existe uma refeição com esse nome.';

  @override
  String get alimentos => 'Alimentos';

  @override
  String get novoAlimento => 'Novo alimento';

  @override
  String get editarAlimento => 'Editar alimento';

  @override
  String get unidadeUn => 'unidade';

  @override
  String get preenchaAlimento =>
      'Preencha nome, quantidade e valores nutricionais.';

  @override
  String get alimentoRepetido => 'Já existe um alimento com esse nome.';

  @override
  String iaMediu(String c, String l, String a) {
    return 'IA mediu: $c × $l × $a cm (valores fictícios nesta POC).';
  }

  @override
  String get valoresRotulo =>
      'Valores do rótulo: exemplo fixo nesta POC, não vêm da sua foto.';

  @override
  String get confiraValores =>
      'Confira os valores (sem rótulo, preencha à mão)';

  @override
  String get quantidadeReferencia => 'Quantidade de referência';

  @override
  String get unidadeDeMedida => 'Unidade de medida';

  @override
  String get carboidratoG => 'Carboidrato (g)';

  @override
  String get gorduraG => 'Gordura (g)';

  @override
  String get proteinaG => 'Proteína (g)';

  @override
  String get caloriaKcal => 'Caloria (kcal)';

  @override
  String get seloProteina => 'P';

  @override
  String get seloCarbo => 'C';

  @override
  String get seloGordura => 'G';

  @override
  String resumoMacros(int p, int c, int g) {
    return 'P $p g · C $c g · G $g g';
  }

  @override
  String get utensilios => 'Utensílios';

  @override
  String get recipientes => 'Recipientes';

  @override
  String get colheres => 'Colheres';

  @override
  String get buscarColher => 'Buscar colher';

  @override
  String get buscarRecipiente => 'Buscar recipiente';

  @override
  String get novaColher => 'Nova colher';

  @override
  String get novoRecipiente => 'Novo recipiente';

  @override
  String get nadaEncontrado => 'Nada encontrado.';

  @override
  String gramasDeAgua(String g) {
    return '$g g de água';
  }

  @override
  String get editarColher => 'Editar colher';

  @override
  String get editarRecipiente => 'Editar recipiente';

  @override
  String get iaAnalisando => 'IA analisando as fotos...';

  @override
  String iaMediuBalanca(String c, String l, String a) {
    return 'IA mediu: $c × $l × $a cm (valores fictícios nesta POC). Peso lido na balança: exemplo fixo, confira abaixo.';
  }

  @override
  String get capacidadeMl => 'Capacidade (ml)';

  @override
  String get pesoDaAgua => 'Peso da água na balança (g)';

  @override
  String get comprimentoCm => 'Comprimento (cm)';

  @override
  String get larguraCm => 'Largura (cm)';

  @override
  String get deUmNome => 'Dê um nome';

  @override
  String get informeNomeCapacidade => 'Informe o nome e a capacidade.';

  @override
  String get treino => 'Treino';

  @override
  String get meuTreino => 'Meu treino';

  @override
  String get maquinas => 'Máquinas';

  @override
  String get novaMaquina => 'Nova máquina';

  @override
  String get fotografarMaquina => 'Fotografar máquina';

  @override
  String get nenhumaMaquina => 'Nenhuma máquina no catálogo.';

  @override
  String modeloAjustar(String letras) {
    return 'Modelo de treino: $letras · Ajustar';
  }

  @override
  String treinoLetra(String letra) {
    return 'Treino $letra';
  }

  @override
  String feitosDe(int feitos, int total) {
    return '$feitos de $total concluídos';
  }

  @override
  String get toqueEditar => 'Toque em Editar para adicionar.';

  @override
  String get adicionarExercicio => 'Adicionar exercício';

  @override
  String excluirNome(String nome) {
    return 'Excluir $nome';
  }

  @override
  String concluirNome(String nome) {
    return 'Concluir $nome';
  }

  @override
  String get novoExercicio => 'Novo exercício';

  @override
  String get exercicio => 'Exercício';

  @override
  String get repeticao => 'Repetição';

  @override
  String get preenchaExercicio => 'Preencha o exercício e a repetição.';

  @override
  String get modeloDeTreino => 'Modelo de treino';

  @override
  String get toqueNaLetra => 'Toque na letra para mudar o grupo de treino.';

  @override
  String get cadastreMaquinas =>
      'Cadastre as máquinas na aba Máquinas para separar o treino.';

  @override
  String get substituirTreino => 'Substituir o treino atual? Toque de novo';

  @override
  String get separarTreino => 'Separar meu treino';

  @override
  String get queMaquina => 'Que máquina é essa?';

  @override
  String get exemploMaquina =>
      'Exemplo da POC: o nome sugerido não vem da foto. Confirme ou escolha outro.';

  @override
  String get grupoMuscular => 'Grupo muscular';

  @override
  String get adicionarAoCatalogo => 'Adicionar ao catálogo';

  @override
  String get deNomeAMaquina => 'Dê um nome à máquina.';

  @override
  String get maquinaRepetida => 'Essa máquina já está no catálogo.';

  @override
  String get grupoPeito => 'Peito';

  @override
  String get grupoCostas => 'Costas';

  @override
  String get grupoPernas => 'Pernas';

  @override
  String get grupoOmbro => 'Ombro';

  @override
  String get grupoBiceps => 'Bíceps';

  @override
  String get grupoTriceps => 'Tríceps';

  @override
  String get grupoAbdomen => 'Abdômen';

  @override
  String get naoAbriuCamera =>
      'Não foi possível abrir a câmera. Use a galeria.';

  @override
  String passoDe(int atual, int total) {
    return 'Passo $atual de $total';
  }

  @override
  String get vamosLa => 'Vamos lá';

  @override
  String get usarDaGaleria => 'Usar da galeria';

  @override
  String get cadastrarSemFoto => 'Cadastrar sem foto';

  @override
  String get ficouBoa => 'Ficou boa?';

  @override
  String get tirarOutra => 'Tirar outra';

  @override
  String get usarFoto => 'Usar foto';

  @override
  String get tirarFoto => 'Tirar foto';

  @override
  String get pularFoto => 'Pular esta foto';

  @override
  String get naoTemRotulo => 'Não tem rótulo';

  @override
  String get naoPrecisoMedir => 'Não preciso medir';

  @override
  String get fotoDeFrente => 'Foto de frente';

  @override
  String get fotoNaDiagonal => 'Foto na diagonal';

  @override
  String get deCimaComTrena => 'De cima, com a trena';

  @override
  String get deLadoTrenaEmPe => 'De lado, com a trena em pé';

  @override
  String get baseNaMesa => 'Base na mesa, trena em pé ao lado';

  @override
  String get numeroNoTracejado => 'Número do visor dentro do tracejado';

  @override
  String get recipienteFrenteMini => 'Centralize o recipiente no tracejado';

  @override
  String get recipienteFrente =>
      'Esta é uma foto de representação do recipiente, para você identificá-lo depois. Fotografe de frente.';

  @override
  String get recipienteDiagonalMini => 'Encaixe o recipiente no tracejado';

  @override
  String get recipienteDiagonal =>
      'Ainda para identificação: incline o celular e mostre o recipiente na diagonal, se possível.';

  @override
  String get recipienteCimaMini => 'Recipiente no centro, trena junto à borda';

  @override
  String get recipienteCima =>
      'Agora é para medir. Coloque a trena ao lado do recipiente e fotografe de cima, com os números legíveis.';

  @override
  String get recipienteLado =>
      'Deixe a trena em pé ao lado do recipiente e fotografe na altura dele, para a IA medir a altura.';

  @override
  String get recipienteBalancaTitulo => 'Cheio de água, na balança';

  @override
  String get recipienteBalanca =>
      'Zere a balança com o recipiente vazio, encha de água e fotografe o visor mostrando o peso.';

  @override
  String get colherFrenteMini => 'Centralize a colher no tracejado';

  @override
  String get colherFrente =>
      'Esta é uma foto de representação da colher, para você identificá-la depois.';

  @override
  String get colherDiagonalMini => 'Encaixe a colher no tracejado';

  @override
  String get colherDiagonal =>
      'Ainda para identificação: incline o celular e mostre a colher na diagonal, se possível.';

  @override
  String get colherCimaMini => 'Trena ao lado, do cabo à ponta';

  @override
  String get colherCima =>
      'Agora é para medir. Coloque a trena ao lado da colher e fotografe de cima, com os números legíveis.';

  @override
  String get colherLadoMini => 'Colher na mesa, trena em pé ao lado';

  @override
  String get colherLado =>
      'Deixe a trena em pé ao lado da colher e fotografe na altura dela, para a IA medir a profundidade.';

  @override
  String get colherBalancaTitulo => 'Cheia de água, na balança';

  @override
  String get colherBalanca =>
      'Zere a balança com a colher vazia, encha de água até a borda e fotografe o visor.';

  @override
  String get alimentoFotoTitulo => 'Foto do alimento';

  @override
  String get alimentoFotoMini => 'Centralize o alimento no tracejado';

  @override
  String get alimentoFoto =>
      'Foto de representação, para você identificar o alimento na lista.';

  @override
  String get tabelaNutricional => 'Tabela nutricional';

  @override
  String get tabelaMini => 'Tabela inteira dentro do tracejado';

  @override
  String get tabelaTexto =>
      'Fotografe a tabela nutricional de frente, sem reflexos, para a IA preencher os valores.';

  @override
  String get porcaoCimaMini => 'Alimento no centro, trena junto à borda';

  @override
  String get porcaoCima =>
      'Coloque a porção de referência com a trena ao lado e fotografe de cima.';

  @override
  String get porcaoLado =>
      'Deixe a trena em pé ao lado da porção e fotografe na altura dela.';

  @override
  String get pratoTitulo => 'Seu prato e sua mão';

  @override
  String get pratoMini => 'Prato no círculo, mão aberta ao lado';

  @override
  String get pratoTexto =>
      'Fotografe o prato de cima, com a sua mão aberta ao lado, na mesma altura. Ela serve de referência de tamanho.';

  @override
  String get maquinaTitulo => 'Foto da máquina';

  @override
  String get maquinaMini => 'A máquina inteira dentro do tracejado';

  @override
  String get maquinaTexto =>
      'Fotografe a máquina inteira, de frente ou na diagonal, para ela entrar no catálogo da sua academia.';

  @override
  String get email => 'E-mail';

  @override
  String get exemploEmail => 'exemplo@gmail.com';

  @override
  String get senha => 'Senha';

  @override
  String get emailInvalido => 'Informe um e-mail válido.';

  @override
  String get senhaCurta => 'A senha precisa ter ao menos 4 caracteres.';

  @override
  String get informeSeuNome => 'Informe seu nome.';

  @override
  String get senhasNaoConferem => 'As senhas não conferem.';

  @override
  String get aceiteOsTermos => 'Leia e aceite os termos para criar a conta.';

  @override
  String get criarConta => 'Criar conta';

  @override
  String get seuNome => 'Seu nome';

  @override
  String get repitaSenha => 'Repita a senha';

  @override
  String get alterarSenha => 'Alterar senha';

  @override
  String get senhaAlterada => 'Senha alterada (simulação: nada é guardado).';

  @override
  String get sairDaConta => 'Sair da conta';

  @override
  String get querSair =>
      'Quer mesmo sair? Seus dados continuam salvos neste aparelho.';

  @override
  String get simSair => 'Sim, sair';

  @override
  String get conectadoGoogle => 'Conectado com o Google';

  @override
  String get duvidasOuSugestoes => 'Dúvidas ou sugestões';

  @override
  String get reverTutorial => 'Rever tutorial';

  @override
  String get novaSenha => 'Nova senha';

  @override
  String get repitaNovaSenha => 'Repita a nova senha';

  @override
  String get esqueciSenha => 'Esqueci a senha';

  @override
  String get recuperacaoSimulada =>
      'Pedido registrado. A recuperação ainda é simulada: nenhum e-mail foi enviado.';

  @override
  String get emailDaConta => 'E-mail da conta';

  @override
  String get enviarLink => 'Enviar link';

  @override
  String get entrar => 'Entrar';

  @override
  String get ou => 'ou';

  @override
  String get continuarGoogle => 'Continuar com o Google';

  @override
  String get termosDeUso => 'Termos de uso';

  @override
  String get liEAceito => 'Li e aceito';

  @override
  String get liEAceitoOs => 'Li e aceito os ';

  @override
  String get incluindoUsoDados =>
      ', incluindo o uso dos meus dados e o envio de mensagens, fotos e áudios do chat à IA.';

  @override
  String get semConexaoInternet => 'Sem conexão com a internet.';

  @override
  String poucoEspaco(int minimo, int livre) {
    return 'Pouco espaço: libere pelo menos $minimo MB (há $livre MB).';
  }

  @override
  String get memoriaInsuficiente =>
      'Memória insuficiente: o app precisa de um aparelho com 2 GB de RAM ou mais.';

  @override
  String get verificandoAparelho => 'Verificando o aparelho...';

  @override
  String get tentarDeNovo => 'Tentar de novo';

  @override
  String get entrarOffline => 'Entrar offline';

  @override
  String get suporteSaudacao => 'Oi! Mande sua dúvida ou sugestão por aqui.';

  @override
  String get suporteResposta =>
      'Anotado! O suporte ainda é simulado: a mensagem fica só neste aparelho.';

  @override
  String get guia1Titulo => 'Primeiro: quem é você, monstro?';

  @override
  String get guia1Texto =>
      'Em Config, no lado Conta, informe nome, idade, sexo, altura, peso atual, peso objetivo e a data da avaliação. É com isso que a dieta é calculada.';

  @override
  String get guia2Titulo => 'Biotipo e meta';

  @override
  String get guia2Texto =>
      'Em Config, no lado Dieta, vá até Referência diária. Escolha o objetivo (ganho de massa, perda de gordura ou customizada) e o seu tipo de corpo: ectomorfo, mesomorfo ou endomorfo. As calorias mudam na hora.';

  @override
  String get guia3Titulo => 'Seus alimentos';

  @override
  String get guia3Texto =>
      'Em Alimentos, toque em Novo alimento para cadastrar o que você come. Confira os valores antes de salvar. Para mudar um, toque nele e em Editar.';

  @override
  String get guia4Titulo => 'Recipientes e colheres';

  @override
  String get guia4Texto =>
      'Em Utensílios, cadastre seus potes, marmitas e colheres. Com eles dá para medir a comida em colheradas, sem balança toda hora.';

  @override
  String get guia5Titulo => 'Treino, se você treina';

  @override
  String get guia5Texto =>
      'Em Treino ficam seus exercícios por dia, com exemplos. Toque em Editar para ajustar e marque o que fizer. Não treina? Pode seguir em frente.';

  @override
  String get guia6Titulo => 'Refeições e eu, o Tonhão';

  @override
  String get guia6Texto =>
      'Em Refeições, toque num alimento para mudar a quantidade, use Editar para montar e ordenar, e Concluir quando comer. Precisando, me chame no botão redondo: tiro dúvidas e ajusto o app com você. Bora!';

  @override
  String get pular => 'Pular';

  @override
  String get comecar => 'Começar';

  @override
  String get segureMicrofone => 'Segure o microfone para gravar.';

  @override
  String get libereMicrofone => 'Libere o microfone para gravar áudio.';

  @override
  String get naoGravou => 'Não consegui gravar o áudio.';

  @override
  String limiteFotos(int limite) {
    return 'Dá para mandar até $limite fotos de cada vez.';
  }

  @override
  String get enviarFotos => 'Enviar fotos';

  @override
  String get escolherDaGaleria => 'Escolher da galeria';

  @override
  String fiqueiComPrimeiras(int limite) {
    return 'Fiquei com as $limite primeiras.';
  }

  @override
  String get naoAbriuFoto => 'Não consegui abrir a foto.';

  @override
  String get falaPensa => 'Hmm, deixa eu ver...';

  @override
  String get falaFlex => 'ISSO, MONSTRO!';

  @override
  String get falaNormal => 'Bora treinar a dieta!';

  @override
  String nivel(int n) {
    return 'Nível $n';
  }

  @override
  String xpPorRefeicao(int xp) {
    return '$xp/100 XP · +10 por refeição concluída';
  }

  @override
  String get pausarAudio => 'Pausar áudio';

  @override
  String get ouvirAudio => 'Ouvir áudio';

  @override
  String get naoTocouAudio => 'Não consegui tocar esse áudio.';

  @override
  String get acaoProposta => 'AÇÃO PROPOSTA';

  @override
  String get verDetalhes => 'Ver detalhes';

  @override
  String get aplicar => 'Aplicar';

  @override
  String get aplicado => 'Aplicado';

  @override
  String get voltarAtras => 'Voltar atrás';

  @override
  String get desfeitoStatus => 'Desfeito';

  @override
  String get naoAplicado => 'Não aplicado';

  @override
  String get cancelado => 'Cancelado';

  @override
  String get detalhesDaProposta => 'Detalhes da proposta';

  @override
  String removerFoto(int n) {
    return 'Remover foto $n';
  }

  @override
  String get enviarFoto => 'Enviar foto';

  @override
  String get legendaOpcional => 'Legenda (opcional)';

  @override
  String get gravarAudio => 'Gravar áudio';

  @override
  String get arrasteCadeado => '‹ arraste até o cadeado';

  @override
  String get limite10Minutos => 'Limite de 10 minutos';

  @override
  String get pausado => 'Pausado';

  @override
  String get gravando => 'Gravando';

  @override
  String get descartarAudio => 'Descartar áudio';

  @override
  String get continuarGravacao => 'Continuar gravação';

  @override
  String get pausarGravacao => 'Pausar gravação';

  @override
  String get enviarAudio => 'Enviar áudio';

  @override
  String get naoAplicouMudanca => 'Não consegui aplicar essa mudança.';

  @override
  String get tonhaoSaudacao =>
      'Fala, monstro! Sou o Tonhão. Me pergunta sobre sua dieta e seu treino, ou pede pra eu ajustar alguma coisa.';

  @override
  String get tonhaoPreparei => 'Preparei, é só confirmar aqui embaixo.';

  @override
  String get tonhaoSemResposta =>
      'Me enrolei nessa, monstro. Pode pedir de um jeito mais direto?';

  @override
  String get tonhaoSemChave =>
      'Ainda estou sem cérebro: falta a chave do Gemini. Preencha GEMINI_API_KEY no arquivo .env e rode o app de novo.';

  @override
  String get tonhaoChaveInvalida =>
      'A chave do Gemini foi recusada. Confira o valor no .env.';

  @override
  String get tonhaoLimite =>
      'Passei do limite de uso do Gemini. Espera um pouco e tenta de novo.';

  @override
  String get tonhaoSemConexao =>
      'Não consegui falar com o Gemini. Confira a internet e tenta de novo.';

  @override
  String get tonhaoSobrecarregado =>
      'O Gemini está lotado agora, em todos os modelos que tentei. Espera um pouco e manda de novo.';

  @override
  String get tonhaoFalha =>
      'O Gemini não respondeu direito agora. Tenta de novo daqui a pouco.';

  @override
  String tonhaoErroStatus(String mensagem, int status) {
    return '$mensagem (erro $status)';
  }

  @override
  String get tonhaoFeito => 'Feito, monstro!';

  @override
  String get tonhaoDesfeito => 'Voltei como estava antes.';

  @override
  String get tonhaoNaoDesfez =>
      'Não consegui voltar: esses dados já mudaram de outro jeito.';

  @override
  String get sugestaoMeta => 'Quanto falta pra bater a meta?';

  @override
  String get sugestaoColheres => 'Quantas colheres de arroz no almoço?';

  @override
  String get sugestaoTreinei => 'Treinei e gastei 500 kcal';

  @override
  String get sugestaoTroca => 'Troque o arroz do almoço por macarrão';

  @override
  String get sugestaoProximoTreino => 'Qual é o meu próximo treino?';

  @override
  String get lembretePrimeiraTitulo => 'Acorda, monstro! 💪';

  @override
  String lembretePrimeiraTexto(String refeicao) {
    return '$refeicao na mesa. Monstro em jejum não cresce, bora!';
  }

  @override
  String get lembreteUltimaTitulo => 'Última do dia, monstro! 🌙';

  @override
  String lembreteUltimaTexto(String refeicao) {
    return 'Fecha com chave de ouro: $refeicao. Depois marca lá que eu quero ver.';
  }

  @override
  String get lembreteBoraTitulo => 'Bora comer, monstro! 🍗';

  @override
  String lembreteBoraTexto(String refeicao) {
    return 'Chegou a hora: $refeicao. Sem furar a dieta, hein!';
  }

  @override
  String get lembreteShapeTitulo => 'Olha o shape! 🔥';

  @override
  String lembreteShapeTexto(String refeicao) {
    return '$refeicao esperando por você. Marca como concluída que vale +10 XP.';
  }

  @override
  String get lembreteCobrarTitulo => 'Tonhão passando pra cobrar 👀';

  @override
  String lembreteCobrarTexto(String refeicao) {
    return 'E aí, já bateu o prato? $refeicao agora, sem desculpa!';
  }

  @override
  String get canalLembretes => 'Horários das refeições';

  @override
  String get canalLembretesDescricao => 'O Tonhão avisa a hora de comer';

  @override
  String mudancas(int n) {
    return '$n mudanças';
  }

  @override
  String informeChave(String chave) {
    return 'Informe \"$chave\".';
  }

  @override
  String precisaSerNumero(String chave) {
    return '\"$chave\" precisa ser um número.';
  }

  @override
  String deveFicarEntre(String chave, String minimo, String maximo) {
    return '\"$chave\" deve ficar entre $minimo e $maximo.';
  }

  @override
  String naoAchei(String tipo, String busca, String opcoes) {
    return 'Não achei $tipo \"$busca\". Existem: $opcoes.';
  }

  @override
  String maisDeUm(String tipo, String busca, String opcoes) {
    return 'Há mais de um $tipo parecido com \"$busca\": $opcoes.';
  }

  @override
  String get tipoRefeicao => 'refeição';

  @override
  String get tipoAlimento => 'alimento';

  @override
  String get tipoExercicio => 'exercício';

  @override
  String get propostaAntiga =>
      'Essa proposta é antiga e não pode mais ser aplicada.';

  @override
  String get naoPodeDesfazer => 'Essa mudança não pode ser desfeita.';

  @override
  String get registrarTreino => 'Registrar treino';

  @override
  String get metaVoltaAoNormal => 'A meta volta ao normal';

  @override
  String kcalDivididas(int kcal) {
    return '+$kcal kcal divididas entre as refeições pendentes';
  }

  @override
  String jaConcluida(String nome) {
    return '$nome já está concluída.';
  }

  @override
  String naoConcluida(String nome) {
    return '$nome não está concluída.';
  }

  @override
  String kcalPlanejadas(int kcal) {
    return '$kcal kcal planejadas';
  }

  @override
  String desfazerNome(String nome) {
    return 'Desfazer $nome';
  }

  @override
  String get voltaPendente => 'Volta a ficar pendente';

  @override
  String get nomeAte30 => 'O nome pode ter até 30 letras.';

  @override
  String novaRefeicaoNome(String nome) {
    return 'Nova refeição: $nome';
  }

  @override
  String get unicaRefeicao => 'Não dá para excluir a única refeição.';

  @override
  String get outrasDividem => 'As outras refeições dividem a porcentagem dela';

  @override
  String jaTem(String refeicao, String alimento) {
    return '$refeicao já tem $alimento.';
  }

  @override
  String naoTem(String refeicao, String alimento) {
    return '$refeicao não tem $alimento.';
  }

  @override
  String removerDe(String nome) {
    return 'Remover de $nome';
  }

  @override
  String trocarAlimentoEm(String nome) {
    return 'Trocar alimento em $nome';
  }

  @override
  String jaCadastrado(String nome) {
    return '$nome já está cadastrado.';
  }

  @override
  String get unidadeInvalida => 'Unidade deve ser g, ml ou unidade.';

  @override
  String cadastrarNome(String nome) {
    return 'Cadastrar $nome';
  }

  @override
  String get digaOQueMudar => 'Diga o que mudar na meta.';

  @override
  String get atualizarReferencia => 'Atualizar a referência diária';

  @override
  String get registrarPeso => 'Registrar peso';

  @override
  String pesoMeta(String antes, String depois, String resumo) {
    return '$antes → $depois kg · meta $resumo';
  }

  @override
  String get concluirExercicio => 'Concluir exercício';

  @override
  String get desmarcarExercicio => 'Desmarcar exercício';

  @override
  String get nomeOuRepeticaoLongos => 'Nome ou repetição longos demais.';

  @override
  String treinoInexistente(String letra, String letras) {
    return 'Não existe treino $letra. Há: $letras.';
  }

  @override
  String get removerExercicio => 'Remover exercício';
}
