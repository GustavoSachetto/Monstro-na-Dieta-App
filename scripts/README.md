# Scripts

Ferramentas de apoio ao desenvolvimento. Precisam só do Node.js 18 ou superior, sem instalar dependências.

## Verificação da arquitetura

```bash
node scripts/architecture/check.js                    # roda todas as regras
node scripts/architecture/check.js domain-isolada     # roda só uma (ou mais) regra
node scripts/architecture/check.js --list             # lista as regras
```

Sai com código 0 quando tudo está íntegro e 1 quando há violações, então serve em CI e em hooks de git. Exemplo de hook (`.git/hooks/pre-commit`):

```bash
#!/bin/sh
node scripts/architecture/check.js
```

### Execução automática antes do Flutter

| Onde | Como |
|---|---|
| Terminal | `node scripts/flutter.js <argumentos>` roda a verificação e só então chama `flutter <argumentos>`. Em caso de violação, o Flutter não executa e o código de saída é 1. |
| VS Code | `.vscode/launch.json` usa `preLaunchTask: verificar-arquitetura` (definida em `.vscode/tasks.json`). |
| Claude Code | O hook `PreToolUse` chama `scripts/hooks/antes-do-flutter.js`. Se o comando contém `flutter` e há violação, ele é bloqueado (código 2) com o relatório. O `.claude/` fica fora do Git, então cada pessoa cria o seu `.claude/settings.json` (modelo abaixo). |

Modelo do `.claude/settings.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash|PowerShell",
        "hooks": [{ "type": "command", "command": "node scripts/hooks/antes-do-flutter.js" }]
      }
    ]
  }
}
```

Rodar `flutter` direto no terminal não passa pela verificação. Para forçar isso em todo commit, use o hook de git mostrado acima.

### Regras

| Regra | O que garante |
|---|---|
| `estrutura-de-pastas` | Cada feature tem só `data`, `domain` e `presentation`, com as subpastas `datasource/model/repository`, `entity/repository/usecase` e `bloc/page/widget`. |
| `domain-isolada` | `domain` só importa `domain` (da própria feature ou de outras), `core/error`, `core/utils` e `core/consts`, além de `dart:*` e `injectable`. Nada de Flutter, SQLite, HTTP ou `data`/`presentation`. |
| `data-isolada` | `data` não importa `presentation`, `core/ui`, `core/injection`, nem pacotes de UI, de bloc ou `get_it`. |
| `presentation-isolada` | `presentation` (e `core/ui`) nunca importa `data`, `core/database`, `core/client`, SQLite nem `http`. |
| `core-independente` | `core/client`, `config`, `consts`, `database`, `error`, `log` e `utils` não importam nenhuma feature. |
| `core-puro` | `core/consts`, `core/error` e `core/utils` são Dart puro. |
| `entidades-sem-di` | Entidades e models não usam `injectable` nem `get_it`. |
| `datasource-contrato` | Todo datasource tem contrato abstrato e implementação em `_impl.dart`, anotada para injeção, dentro de `local/` ou `remote/`. |
| `nomes-de-arquivos` | `data/repository/*_impl.dart`, `*_usecase.dart` com classe `*UseCase`, `*_bloc.dart` em `presentation/bloc` com `Cubit` ou `Bloc`, e sem `BuildContext` ou `AppLocalizations` no `domain`. |
| `sem-comentarios-internos` | Sem comentários `//` nem comentários no fim da linha; `///` só em declarações. |

### Exceções

Exceções conhecidas ficam em `scripts/architecture/architecture.config.js`, na chave `exceptions`, sempre com o motivo. Hoje existem duas famílias:

- O agente do assistente (`agente.dart`, `escritas.dart` e `acao_proposta.dart`) importa `core/ui/l10n`, porque devolve os textos já traduzidos.
- Dois auxiliares de áudio com import condicional por plataforma, que não têm contrato abstrato.

Antes de adicionar uma exceção, tente corrigir o código. Se ela for mesmo necessária, registre o motivo no mesmo commit.

### Estrutura

```
scripts/architecture/
  check.js                    ponto de entrada
  executar.js                 roda o check.js como subprocesso (usado pelo wrapper e pelo hook)
  architecture.config.js      parâmetros e exceções
  lib/                        leitura de arquivos, imports, classificação de camadas e relatório
  rules/                      uma regra por arquivo (exporta id, titulo e verificar)
```

Para criar uma regra nova, adicione um arquivo em `rules/` que exporte `{ id, titulo, verificar(contexto) }`, devolvendo uma lista de `{ arquivo, linha, mensagem }`, e registre-o em `rules/index.js`.
