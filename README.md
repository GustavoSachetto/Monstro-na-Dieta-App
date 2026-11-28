# Monstro na Dieta

App Flutter (Android, iOS e web) com os dados salvos em **SQLite no próprio aparelho**. Ainda não há API nem login.

## Rodar

```bash
flutter pub get
flutter run -d chrome     # web
flutter run               # aparelho ou emulador conectado
```

Na web, o SQLite roda em WebAssembly com `web/sqlite3.wasm` e `web/sqflite_sw.js`. Se atualizar o `sqflite_common_ffi_web`, gere de novo:

```bash
dart run sqflite_common_ffi_web:setup
```

## Verificar

```bash
flutter analyze
flutter test
```

- `test/regras_test.dart`: regras de negócio sobre um SQLite em memória.
- `test/telas_test.dart`: abre as telas em 360 px; um estouro de layout falha o teste.

## Arquitetura

Clean Architecture por área:

```
lib/
  main.dart, app.dart
  core/
    storage/     banco, esquema e dados de exemplo
    di/          montagem das dependências
    routes/      menu e navegação
    captura/     passo a passo da câmera
    data/ domain/ utils/ widgets/ theme/
  features/<área>/
    domain/        entidades, contratos dos repositórios e regras
    data/          implementação dos repositórios em SQLite
    presentation/  telas e controladores (ChangeNotifier)
```

A `presentation` conhece só o `domain`; as implementações de `data` são ligadas em `core/di/injector.dart`. **Para trocar o SQLite por uma API**, escreva novas implementações dos contratos `*Repository` e troque-as ali.

## Entidades

Todas as do DER, com ids inteiros sequenciais:

| Área | Entidades |
|---|---|
| Dieta | Usuario, Avaliacao, MetaDieta |
| Alimentos | Alimento |
| Utensílios | Utensilio |
| Refeições | Refeicao, RefeicaoAlimento, Dia, RegistroRefeicao, RegistroItem |
| Treino | GrupoMuscular, Maquina, PlanoTreino, Treino (com `treino_grupo`), Exercicio, ExercicioConcluido |
| Assistente | MensagemChat, AcaoProposta |
| Comum | Foto |

Diferenças do esquema local em relação ao DER:

- `foto.dados` guarda os bytes da imagem; `url` fica reservado para quando houver servidor.
- `alimento.ativo` permite excluir sem apagar o histórico.

## O que é simulado

Como na POC: leitura das fotos (medidas, rótulo, balança, prato e máquina) e o áudio do chat. O Tonhão em texto é real (veja abaixo).

## Dados

O banco é criado com exemplos na primeira execução (`core/storage/seed.dart`). Para zerar, desinstale o app ou limpe os dados do site no navegador. Ao mudar o esquema depois de publicado, aumente a versão em `app_database.dart` e escreva a migração.

## Créditos

Ícones [Lucide](https://lucide.dev) (ISC) e fonte Plus Jakarta Sans (OFL, em `assets/fonts/OFL.txt`).

## Tonhão (agente com Gemini)

1. Crie uma chave em https://aistudio.google.com/apikey.
2. Coloque-a no arquivo `.env` (se não existir, copie de `.env.example`). Ele não vai para o Git.
3. Rode normalmente com `flutter run`: o app carrega o `.env` sozinho. Ao mudar o arquivo, pare e rode de novo.

O `.env` precisa existir para compilar, mesmo vazio. Sem a chave o app funciona, e o chat explica o que falta.

| Peça | Onde |
|---|---|
| Textos e instruções para a IA | `features/assistente/domain/prompts.dart` |
| Ferramentas de consulta e de escrita | `features/assistente/domain/ferramentas/` |
| Laço do agente | `features/assistente/domain/agente.dart` |
| Chamada REST ao Gemini (Interactions API) | `features/assistente/data/modelo_gemini.dart` |
| Modelo principal, reservas e limites | `core/config/ia_config.dart` |

- **Escritas pedem confirmação:** o modelo só cria uma proposta; o app grava quando o usuário toca em Aplicar, validando de novo. Várias mudanças de uma resposta vão em um cartão só (se uma falhar, nenhuma fica), e a aplicação mais recente pode ser desfeita (`core/data/diario_sqlite.dart`).
- **Dados enviados ao Google:** a conversa e o que as ferramentas consultam (sexo, idade, peso, altura, dieta e treino). Nome e e-mail não são enviados. Fotos só vão quando o usuário as anexa no chat (as dos cadastros ficam no aparelho); até 5 por mensagem, e as 8 mais recentes seguem como contexto.
- **Antes de publicar:** a chave embutida no app pode ser extraída. Passe as chamadas por um servidor seu e informe o usuário sobre o envio dos dados (LGPD).
- **Nova ferramenta:** adicione em `consultas.dart` ou `escritas.dart` e a descrição em `prompts.dart`.

## Login

**Simulado** (`features/auth/data/auth_repository_simulado.dart`): aceita qualquer e-mail válido com senha de 4 caracteres ou mais, e o botão do Google não fala com o Google. Não protege nada; a senha não é guardada. Antes de publicar, troque por uma implementação real de `AuthRepository`.

## Memória da conversa

Seguem ao Gemini no máximo 6 mensagens na íntegra. O que passa disso é resumido pelo próprio modelo (uma chamada extra de vez em quando) e guardado em `resumo_conversa`: ficam até 3 resumos, e o mais antigo é sobrescrito. Os limites estão em `core/config/ia_config.dart`.

## Áudio e suporte

No chat, segurar o microfone grava e soltar envia; arrastar até o cadeado trava, e então dá para pausar e continuar (limite de 10 minutos). O áudio fica no SQLite e pode ser ouvido, mas ainda não é enviado ao Gemini. A tela "Dúvidas ou sugestões" (Config → Conta) é uma conversa **simulada**: não há servidor, nada sai do aparelho.

## Quantidades

As porções são calculadas pela meta. Tocando num alimento da refeição dá para fixar outra quantidade (os demais se ajustam) ou voltar ao automático.
No modo Editar, as setas de cada refeição mudam a ordem delas.

Em Alimentos e Utensílios, abrir um item mostra **Editar** e **Excluir**. A edição abre em um painel e mantém as fotos; mudar a unidade de um alimento devolve as quantidades dele ao automático.

## Lembretes

Cada refeição vira uma notificação diária, distribuída entre 8h e 20h (rotina de 8h às 21h; ver `features/notificacoes/domain/lembretes.dart`). A agenda se refaz quando as refeições mudam e é cancelada ao sair da conta. Só Android e iOS.

## Abertura

Antes de entrar, o app exige internet, 200 MB livres e 2 GB de RAM (limites em `features/abertura/domain/condicoes_aparelho.dart`). RAM e espaço só são medidos no Android e no iOS.

Se só faltar a internet, há **Entrar offline**: o Tonhão fica cinza e indisponível, os cadastros são formulários sem foto e "Comi fora" some. Quando a rede volta (aviso do aparelho ou checagem a cada 10 s), o app mostra "Internet reconectada!" e libera tudo. Se cair durante o uso (checagem a cada 30 s, além do aviso do aparelho), mostra "Internet desconectada." e entra no mesmo modo.

Em todo cadastro por foto há **Cadastrar sem foto**, que abre o formulário direto.

O login tem **Criar conta** e **Esqueci a senha**, também simulados: a conta é a única do aparelho e nenhum e-mail é enviado. O que foi digitado em Criar conta é mantido só na memória até o app ser fechado. O cadastro exige aceitar os termos (`TERMOS_DE_USO` no `.env`, quebras com `\n`), liberado só depois de chegar ao fim do texto.

## Guia do primeiro acesso

No primeiro login o Tonhão explica o app em 6 passos (textos em `features/tutorial/domain/passos.dart`), com Pular e Próximo, e setas no que está sendo explicado. Em Config → Conta, **Rever tutorial** mostra de novo. Depois de concluir ou pular, não aparece mais.

## Tablets

Com 700 de largura ou mais (tablet ou celular deitado), o menu vai para a lateral, as abas usam duas colunas e o Tonhão abre como painel à direita (`core/widgets/responsivo.dart`).

## Ambientes

`AMBIENTE` no `.env`: `DEV` (faixa azul), `HML` (faixa vermelha), `MOCK` (cinza) ou `PRD` (sem faixa; é o padrão se faltar). Vale para o app e, no Android, também para o ícone. Depois de mudar, gere o app de novo. No Android, cada ambiente tem identificador (`.dev`, `.hml`, `.mock`) e nome próprios, então os três ficam instalados juntos, cada um com seus dados. O ícone do iOS não muda.
