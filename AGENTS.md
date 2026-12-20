# Guia para agentes de código

Arquivo único e padrão para qualquer agente (Claude Code, Gemini CLI, Codex, Cursor, Copilot e outros). `CLAUDE.md` e `GEMINI.md` apenas apontam para este arquivo. Em caso de dúvida, vale o que está aqui, depois o `README.md`.

Projeto: **Monstro na Dieta**, app Flutter (Android, iOS e web) de dieta e treino com assistente de IA (Tonhão, via Gemini). Idioma do código, dos nomes e dos textos: **português**.

## Princípio central

**Reutilize antes de criar.** Antes de escrever qualquer classe, função, widget, texto ou tabela, procure se o projeto já tem. Só crie algo novo quando a busca não achar nada que sirva, e então crie no lugar previsto pela arquitetura. Não duplique, não renomeie por gosto, não reorganize o que não foi pedido e não adicione pacotes sem necessidade.

Como procurar: use busca por nome e por conteúdo em `lib/` (por exemplo `rotuloDoDia`, `Cartao`, `Result`), olhe a pasta da feature vizinha e consulte o catálogo de reutilização abaixo.

## Comandos

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # regenera lib/core/injection/injection.config.dart
flutter gen-l10n                                           # regenera os textos após editar os .arb em lib/l10n
node scripts/architecture/check.js                         # verifica a arquitetura (requer Node.js)
flutter analyze                                            # deve terminar sem nenhum aviso
flutter test                                               # todos os testes devem passar
```

- Antes de `flutter ...` rode (ou use `node scripts/flutter.js <comando>`, que já faz isso) a verificação de arquitetura. Se ela falhar, corrija o código; não altere regra nem exceção para fazer passar.
- Rode `build_runner` sempre que mudar anotações do `injectable` (`@injectable`, `@lazySingleton`, `@module`, `env`) ou a assinatura de construtor de classe injetada. Não edite `injection.config.dart` à mão.
- Rode `flutter gen-l10n` ao mudar `lib/l10n/*.arb`. Todo texto novo entra nos dois arquivos (`app_pt.arb` é o modelo, `app_en.arb` a tradução).
- Entrega de uma tarefa: `node scripts/architecture/check.js`, `flutter analyze` e `flutter test` passando. Diga o que não conseguiu rodar.

## Arquitetura

Clean Architecture por feature, com `core/` compartilhado. Descrição completa no `README.md` (seção Arquitetura) e regras de verificação em `scripts/README.md`.

```
lib/
├── main.dart, app.dart
├── l10n/                    .arb e classes geradas
├── core/
│   ├── client/              RestClient (HTTP) e AuthInterceptor
│   ├── config/              AppConfig e IaConfig (leitura do .env)
│   ├── consts/              endpoints e constantes (ApiEndpoints, IaConsts, app_consts)
│   ├── database/            SQLite: abertura, schema, migrações, seed
│   ├── error/               exceptions, failures (FailureCode) e ErrorMapper
│   ├── injection/           injection.dart, register_module.dart, provedores.dart, carga_inicial.dart, injection.config.dart (gerado)
│   ├── log/                 AppLogger, entidades de log e extensão registrar(...)
│   ├── ui/                  theme, routes (shell), widgets, captura, l10n de apoio
│   └── utils/               Result, datas, texto (Dart puro)
└── features/<feature>/
    ├── data/{datasource/{local,remote}, model, repository}
    ├── domain/{entity, repository, usecase}
    └── presentation/{bloc, page, widget}
```

Features existentes: `abertura`, `alimentos`, `assistente`, `auth`, `dia`, `dieta`, `foto`, `idioma`, `notificacoes`, `refeicoes`, `suporte`, `treino`, `tutorial`, `utensilios`. Para algo novo, primeiro veja se cabe numa feature existente. Só crie feature nova para um assunto realmente novo, com as três camadas e apenas as subpastas previstas.

### Regra de dependência

| Camada | Pode importar | Nunca importa |
|---|---|---|
| `domain` | `domain` (de qualquer feature), `core/error`, `core/utils`, `core/consts`, `dart:*`, `injectable` | Flutter, SQLite, HTTP, `data`, `presentation`, `core/ui` |
| `data` | `domain`, `core` (menos `core/ui` e `core/injection`) | `presentation`, pacotes de UI, `get_it` |
| `presentation` | `domain`, blocs de outras features, `core` | `data`, `core/database`, `core/client` |
| `core` de infraestrutura | outras áreas de `core` | `features` |

Única exceção registrada: o agente do assistente (`assistente/domain/usecase/agente.dart`, `ferramentas/escritas.dart`, `entity/acao_proposta.dart`) importa `core/ui/l10n` porque devolve os textos já traduzidos. Não crie outras sem pedido explícito; exceções ficam em `scripts/architecture/architecture.config.js`, com motivo.

### Fluxo de uma chamada

```
Page/Widget -> Bloc (Cubit) -> UseCase -> Repository (contrato) -> RepositoryImpl -> DataSource -> SQLite ou API
```

## Como adicionar uma funcionalidade

Siga esta ordem e pare em cada camada para checar se já existe algo equivalente:

1. **Entidade** em `domain/entity` (Dart puro, imutável). Reaproveite as existentes.
2. **Contrato do repositório** em `domain/repository`. Se já existe um repositório da feature, adicione o método nele.
3. **Caso de uso** em `domain/usecase`: uma classe por operação, `@injectable`, sufixo `UseCase`, arquivo `*_usecase.dart`, método `call`, retorno `Result<T>`.
4. **Model** em `data/model` (`fromMap`, `toMap`, `toEntity`, `fromEntity`). Sem anotação de DI.
5. **Datasource**: contrato abstrato (`x_local_datasource.dart`) e implementação `x_local_datasource_impl.dart`, em `local/` ou `remote/`. A implementação é anotada para DI. Tabela nova: `core/database/schema.dart`, subir a `version` em `app_database.dart` e escrever a migração em `onUpgrade`; atualize `test/migracao_test.dart` se a tabela não existia na versão antiga simulada.
6. **Repositório** em `data/repository/x_repository_impl.dart`, `@LazySingleton(as: ...)`, cada chamada dentro de `ErrorMapper.guard(_categoria, ...)`.
7. **Bloc** em `presentation/bloc` (`Cubit<Estado>`, estado imutável, `*_bloc.dart`). Bloc compartilhado pelo app é `@lazySingleton` e entra em `core/injection/provedores.dart`; bloc de uso local da tela é `@injectable`.
8. **Tela ou widget** em `presentation/page` ou `presentation/widget`, montado com os widgets de `core/ui`.
9. Rode `build_runner`, `gen-l10n` (se houver texto), `check.js`, `analyze` e `test`.

### Onde cada coisa vai

| Preciso de... | Use |
|---|---|
| Tratar falha de leitura ou escrita | `ErrorMapper.guard` no repositório e `Failure` com `FailureCode` |
| Novo erro de negócio | novo valor em `FailureCode` (`core/error/failures.dart`) e a tradução em `core/ui/l10n/failure_l10n.dart` |
| Registrar log | `AppLogger` (`core/log`) |
| Ler variável de ambiente | `AppConfig` ou `IaConfig` (`core/config`); variável nova também em `.env.example` e no README |
| Constante global | `core/consts` |
| Dependência nova (`Database`, `http.Client`...) | `core/injection/register_module.dart` |

## Catálogo de reutilização

### Interface (`lib/core/ui`)

- **Tema e cores:** `theme/app_theme.dart` (`Cores`, `temaDoApp`); o estilo de subtítulo `estiloSub` está em `widgets/comuns.dart`. Nunca escreva cor ou estilo fixo se já existe em `Cores`.
- **Widgets** (`widgets/`): `Tela`, `Titulo`, `TituloComVoltar`, `Botao`, `BotaoEditar`, `BotaoTracejado`, `Cartao`, `Campo`, `CampoSenha`, `Alternador` e `OpcaoAlternador`, `Rotulo`, `Revelar`, `Aviso`, `Vazio`, `SelosMacros` (todos em `comuns.dart`); `ItemLista` e `Busca` (`lista_itens.dart`); `Imagem`, `ImagemPrincipal`, `Miniaturas`, `Avatar` (`imagens.dart`); `Icone` (`icone.dart`); `Carregando`; `BarraMenu` e `ItemMenu`; `GradeMes`, `Passador`, `EstiloDia` (`calendario.dart`); `Balao` (`chat.dart`); `Estreito` e `Grade` (`responsivo.dart`, junto de `telaLarga`); `VersaoApp`; `FaixaDeAmbiente`.
- **Captura de fotos:** `captura/` (`capturar(context, Roteiro.x)`, roteiros e mira). Não implemente outra câmera.
- **Navegação:** `routes/shell.dart` (menu fixo, uma pilha por aba).
- **Ícones e imagens:** `assets/icons` e `assets/images`, sempre via `Icone` ou `Imagem`.

### Textos e formatação

- **Textos nas telas:** `context.l10n.chave` (refaz ao trocar o idioma). Fora de tela (notificações, agente): `textos.chave`. Nunca escreva texto de usuário direto no código.
- **Formatadores** (`core/ui/l10n/formatadores.dart`): `numero`, `nomeDoMes`, `mesEAno`, `iniciaisDaSemana`, `porExtenso`, `horaDe`, `rotuloDoDia`, `nomeDoGrupo`.
- **Datas e texto puros** (`core/utils`): `chaveDia`, `chaveHoje`, `lerData`, `idadeEm`, `semAcento`, `slug`, `lerNumero`.
- **Traduzir falhas:** `failure.localizada` ou `failure.localizar(t)` (`failure_l10n.dart`).

### Estado e dados

- **Blocs existentes** (um por assunto, todos em `presentation/bloc`): `IdiomaBloc`, `ConexaoBloc`, `AuthBloc`, `DietaBloc`, `AlimentosBloc`, `UtensiliosBloc`, `RefeicoesBloc`, `TreinoBloc`, `AssistenteBloc`, `ReproducaoBloc`, `GravacaoBloc`, `TutorialBloc`, `SuporteBloc`. Leia `context.watch<XBloc>()` para reconstruir e `context.read<XBloc>()` para chamar métodos. Não crie um segundo bloc para o mesmo assunto.
- **Resultado:** `Result<T>` (`Success` e `Error`) com `dataOrNull`, `failureOrNull`, `isSuccess`, `fold` e `unwrap` (`core/utils/result.dart`).
- **Banco:** abra e migre só por `core/database`. Nunca use `sqflite` fora de datasources.
- **Fotos e dia:** features `foto` e `dia` já têm datasources usados por alimentos, utensílios, refeições e treino.

## Regras de código

- **Sem comentários dentro de blocos de código.** Nada de `//` e nada de comentário no fim da linha. Só `///` de documentação em declarações (classe, método, campo). Se o código precisa de explicação, melhore o nome ou extraia um método.
- **Nomes em português**, no estilo já usado (`RefeicoesBloc`, `ObterPainelDoDiaUseCase`). Arquivos em `snake_case`. Sufixos: `_usecase.dart`, `_bloc.dart`, `_impl.dart`, `_model.dart`.
- **Entidades mantêm o nome do domínio** (`Alimento`, não `AlimentoEntity`); models levam `Model`.
- **Imutabilidade:** entidades, estados de bloc e models são imutáveis (`final`, `const` quando der).
- **Domain não usa `BuildContext` nem `AppLocalizations`**, exceto a exceção do agente já registrada. `data` não devolve texto traduzido: devolve `Failure` com `FailureCode`, e a tela traduz.
- **Presentation nunca guarda texto traduzido no estado do bloc.** Guarde enum, código ou dado semântico e traduza na tela.
- **Não mostre mensagem crua do backend** ao usuário; mostre o texto do `FailureCode`.
- **Injeção:** `@injectable` para casos de uso e blocs locais, `@lazySingleton` para repositórios, datasources e blocs compartilhados. `getIt` só em `core/injection` e, no máximo, em telas que criam um bloc local (`SuportePage`, `AssistentePage`). Nunca em `domain` ou `data`.
- **Implementações só de aparelho** (microfone, notificações, Gemini, verificação do aparelho) levam `env: [Environment.prod]`, para os testes registrarem fakes.
- **Erros:** não use `try/catch` solto no repositório; use `ErrorMapper.guard`. Não engula exceções sem registrar.
- **Sem `print`.** Para depuração use `debugPrint`; para rastreio duradouro use o `AppLogger`.
- **Segredos:** nunca versione `.env`, chaves ou tokens. Variáveis novas vão no `.env.example` sem valor real.
- **Dependências:** não adicione pacote se o SDK ou um pacote já presente resolve. Se precisar, justifique e atualize a tabela do `README.md`.
- **Idioma de commit e documentação:** português.

## Logs

`AppLogger` (`core/log`) grava eventos de sucesso e de erro no SQLite, no formato de lote JSON (`id_lote`, `enviado_em`, `id_sessao`, `origem`, `eventos`). Registre na **borda**, nunca no `domain`:

- **HTTP:** já é automático no `RestClientImpl` (com `requisicao`). Para nova chamada de API use `RestClient`; não use `http.Client` direto.
- **Repositório:** já é automático em `ErrorMapper.guard`.
- **Bloc:** envolva a chamada do caso de uso com `.registrar(_log, 'categoria', 'acao')` (de `core/log/log_result.dart`); use `soFalhas: true` em carregamentos para não poluir.
- **Padrão de nomes:** categoria em `snake_case` sem acento (`refeicoes`, `autenticacao`); mensagem `<acao>_concluida` ou `<acao>_falhou`.
- **Nunca registre** e-mail, senha, texto de conversa, fotos ou corpo de requisição.

## Testes

Só há **testes de tela** (widget tests): o app inteiro roda em modo local, com SQLite em memória e fakes de microfone, player, notificações, aparelho e Gemini. Nenhum teste chama rede.

```
test/
├── features/<feature>_test.dart   um arquivo por feature (auth, refeicoes, treino, alimentos, utensilios, dieta, assistente, suporte, tutorial, idioma, abertura, logs)
└── core/
    ├── ambiente.dart        Ambiente.montar/iniciar: DI de teste, banco e fakes
    ├── tela.dart            abrirTela e a classe Tela (tocar, digitar, rolar, abrir o Tonhão...)
    ├── dados/massas.dart    massas de dados, sempre gravadas pelos repositórios
    └── fakes/               ModeloFalso, RemotoSimulado, GravadorFalso, TocadorFalso, NotificadorMudo, AparelhoBom, loggerMudo
```

- **Dados de teste ficam fora dos testes.** Quem precisa de um usuário logado, treino registrado, alimento ou conversa antiga chama `Massas.x()` em `abrirTela(tester, massas: ...)`. Não grave dados em `test/*_test.dart` nem pelo banco direto; para uma massa nova, crie o método em `massas.dart` usando o repositório.
- **Teste só pela tela:** abra com `abrirTela`, aja com `Tela` (`tocar`, `digitar...`, `tocarNaAba`, `conversarComOTonhao`) e confira o que o usuário vê. Não crie testes unitários de bloc, caso de uso ou repositório.
- **Nome:** `test/features/<feature>_test.dart`, um `group` por assunto (`'Feature · Assunto'`).
- **Descrição em BDD**, em português: `'Dado ..., quando ..., então ...'`.
- Mudança de banco leva um cenário em `abertura_test.dart` (banco antigo em `Massas.bancoAntigo`). Tela nova entra no arquivo da feature, no celular de 360 px (estouro de layout falha o teste).
- Resposta do Tonhão: `tela.tonhao.roteiro([(ferramenta, argumentos)], fala)`. Falhas do Gemini: `ModeloGemini` com `RemotoSimulado` que lança `ServerException`.

## Antes de entregar

1. Procurou algo existente antes de criar? Reaproveitou widgets, formatadores, casos de uso e blocs?
2. Cada arquivo novo está na camada e na pasta certas, com o nome certo?
3. Textos novos estão nos dois `.arb` e `gen-l10n` rodou?
4. Rodou `build_runner` se mexeu em DI?
5. Sem comentário interno, sem `print`, sem cor ou texto fixo?
6. `node scripts/architecture/check.js`, `flutter analyze` e `flutter test` passam?
7. Atualizou `README.md` se mudou a arquitetura, variável de ambiente ou dependência?
