# Monstro na Dieta — Diagrama de Entidade e Relacionamento

Modelo de dados proposto para o app deixar de ser uma POC (dados no navegador) e passar a ter um banco de dados. Foi derivado do que a POC em `poc/index.html` usa hoje.

Versão visual, sem precisar de extensão: [der.html](der.html).

**Convenções:** `PK` chave primária, `FK` chave estrangeira, `UK` valor único. Os `id` são inteiros sequenciais, gerados pelo banco (auto incremento). Toda tabela de cadastro pertence a um usuário.

## 1. Visão geral

```mermaid
erDiagram
    USUARIO ||--o{ AVALIACAO : "faz"
    USUARIO ||--o{ META_DIETA : "define"
    USUARIO ||--o{ ALIMENTO : "cadastra"
    USUARIO ||--o{ UTENSILIO : "cadastra"
    USUARIO ||--o{ REFEICAO : "planeja"
    USUARIO ||--o{ DIA : "registra"
    USUARIO ||--o{ MAQUINA : "cataloga"
    USUARIO ||--o{ PLANO_TREINO : "monta"
    USUARIO ||--o{ EXERCICIO : "possui"
    USUARIO ||--o{ MENSAGEM_CHAT : "conversa"
```

## 2. Perfil e dieta

```mermaid
erDiagram
    USUARIO {
        int id PK
        string nome
        string email UK
        char sexo "M ou F"
        date data_nascimento
        datetime criado_em
    }
    AVALIACAO {
        int id PK
        int usuario_id FK
        date data
        decimal altura_cm
        decimal peso_kg
    }
    META_DIETA {
        int id PK
        int usuario_id FK
        date vigente_desde
        string objetivo "massa, gordura ou custom"
        string biotipo "ecto, meso ou endo"
        decimal peso_objetivo_kg
        decimal proteina_g_kg
        decimal carbo_g_kg
        decimal gordura_g_kg
        int proteina_g
        int carbo_g
        int gordura_g
        int kcal
    }

    USUARIO ||--o{ AVALIACAO : "faz"
    USUARIO ||--o{ META_DIETA : "define"
```

## 3. Alimentos, utensílios e fotos

```mermaid
erDiagram
    ALIMENTO {
        int id PK
        int usuario_id FK
        string nome
        decimal qtd_referencia
        string unidade "g, ml ou unidade"
        decimal carbo_g
        decimal gordura_g
        decimal proteina_g
        decimal kcal
        decimal comprimento_cm "opcional"
        decimal largura_cm "opcional"
        decimal altura_cm "opcional"
        decimal g_por_colher_sopa "opcional, pesado"
    }
    UTENSILIO {
        int id PK
        int usuario_id FK
        string tipo "recipiente ou colher"
        string nome
        decimal comprimento_cm
        decimal largura_cm
        decimal altura_cm
        decimal capacidade_ml "peso da agua na balanca"
    }
    MAQUINA {
        int id PK
        int usuario_id FK
        int grupo_muscular_id FK
        string nome
    }
    FOTO {
        int id PK
        int alimento_id FK "opcional"
        int utensilio_id FK "opcional"
        int maquina_id FK "opcional"
        int registro_refeicao_id FK "opcional"
        string finalidade "capa, rotulo, trena, balanca ou prato"
        string url
        datetime criado_em
    }

    ALIMENTO |o--o{ FOTO : "tem"
    UTENSILIO |o--o{ FOTO : "tem"
    MAQUINA |o--o{ FOTO : "tem"
```

## 4. Refeições e histórico diário

```mermaid
erDiagram
    REFEICAO {
        int id PK
        int usuario_id FK
        string nome
        int percentual_meta "soma 100 por usuario"
        int ordem
        boolean ativa
    }
    REFEICAO_ALIMENTO {
        int refeicao_id PK, FK
        int alimento_id PK, FK
    }
    DIA {
        int id PK
        int usuario_id FK
        date data "unica por usuario"
        int refeicoes_previstas
        int kcal_gasta_treino
    }
    REGISTRO_REFEICAO {
        int id PK
        int dia_id FK
        int refeicao_id FK "opcional"
        string nome_refeicao "copia"
        string origem "planejada ou fora"
        int kcal_extra_treino
        int peso_total_prato_g "opcional"
        decimal kcal
        decimal proteina_g
        decimal carbo_g
        decimal gordura_g
        datetime concluida_em
    }
    REGISTRO_ITEM {
        int id PK
        int registro_refeicao_id FK
        int alimento_id FK "opcional"
        string descricao "copia"
        decimal quantidade
        string unidade
        decimal kcal
        decimal proteina_g
        decimal carbo_g
        decimal gordura_g
    }
    ALIMENTO {
        int id PK
        string nome
    }
    FOTO {
        int id PK
        string url
    }

    REFEICAO ||--o{ REFEICAO_ALIMENTO : "contem"
    ALIMENTO ||--o{ REFEICAO_ALIMENTO : "aparece em"
    DIA ||--o{ REGISTRO_REFEICAO : "tem"
    REFEICAO |o--o{ REGISTRO_REFEICAO : "origina"
    REGISTRO_REFEICAO ||--o{ REGISTRO_ITEM : "detalha"
    ALIMENTO |o--o{ REGISTRO_ITEM : "referencia"
    REGISTRO_REFEICAO |o--o{ FOTO : "foto do prato"
```

## 5. Treino

```mermaid
erDiagram
    GRUPO_MUSCULAR {
        int id PK
        string nome UK
    }
    MAQUINA {
        int id PK
        int grupo_muscular_id FK
        string nome
    }
    PLANO_TREINO {
        int id PK
        int usuario_id FK
        string modelo "AB, ABC, ABCD ou ABCDE"
        boolean ativo
        datetime criado_em
    }
    TREINO {
        int id PK
        int plano_treino_id FK
        char letra
        int posicao_fila "1 e o proximo"
    }
    TREINO_GRUPO {
        int treino_id PK, FK
        int grupo_muscular_id PK, FK
    }
    EXERCICIO {
        int id PK
        int usuario_id FK
        int treino_id FK "opcional"
        int maquina_id FK "opcional"
        string nome
        string repeticao
        string demonstracao_url "opcional"
        int ordem
        boolean ativo
    }
    DIA {
        int id PK
        date data
    }
    EXERCICIO_CONCLUIDO {
        int dia_id PK, FK
        int exercicio_id PK, FK
        datetime concluido_em
    }

    GRUPO_MUSCULAR ||--o{ MAQUINA : "classifica"
    PLANO_TREINO ||--|{ TREINO : "divide em"
    TREINO ||--o{ TREINO_GRUPO : "trabalha"
    GRUPO_MUSCULAR ||--o{ TREINO_GRUPO : "entra em"
    TREINO |o--o{ EXERCICIO : "lista"
    MAQUINA |o--o{ EXERCICIO : "usa"
    EXERCICIO ||--o{ EXERCICIO_CONCLUIDO : "marcado em"
    DIA ||--o{ EXERCICIO_CONCLUIDO : "acumula"
```

## 6. Assistente (Tonhão)

Na POC o chat é simulado; estas tabelas preparam a versão real.

```mermaid
erDiagram
    MENSAGEM_CHAT {
        int id PK
        int usuario_id FK
        string autor "usuario ou assistente"
        string tipo "texto ou audio"
        text conteudo "texto ou transcricao"
        string audio_url "opcional"
        int duracao_seg "opcional"
        datetime criado_em
    }
    ACAO_PROPOSTA {
        int id PK
        int mensagem_id FK
        string tipo "treino, troca, refeicao, meta"
        json parametros
        string status "pendente, aplicada ou cancelada"
        datetime respondida_em "opcional"
    }

    MENSAGEM_CHAT ||--o| ACAO_PROPOSTA : "propoe"
```

## Regras que o banco ou a API precisam garantir

| Regra | Onde |
|---|---|
| Os percentuais das refeições ativas de um usuário somam 100 | `REFEICAO` |
| Existe no máximo um `DIA` por usuário e data | `DIA` (único em `usuario_id`, `data`) |
| Cada foto pertence a exatamente um dono | `FOTO` (restrição sobre as quatro chaves opcionais) |
| Existe no máximo um plano de treino ativo por usuário | `PLANO_TREINO` |
| Excluir refeição, alimento ou exercício não apaga o histórico | cópias nos registros e campo `ativa`/`ativo` |
| Só o próprio usuário lê e altera os seus dados | API |

## Calculado, não armazenado

- **Porções planejadas:** calculadas a partir da meta e dos alimentos da refeição. Só viram registro quando a refeição é concluída.
- **Dia cumprido ou parcial:** quantidade de registros do dia comparada a `refeicoes_previstas`.
- **Dia de treino:** existe ao menos um `EXERCICIO_CONCLUIDO` no dia.
- **Colheres por alimento:** volume do alimento dividido pela capacidade da colher.
- **XP e nível do Tonhão:** 10 XP por refeição concluída, 100 XP por nível.

## Diferenças em relação à POC

| Na POC | No modelo | Motivo |
|---|---|---|
| Itens ligados pelo nome | Ligados por `id` | Renomear não quebra vínculos |
| Idade digitada | `data_nascimento` | A idade não fica desatualizada |
| Um peso e uma data de avaliação | Várias linhas em `AVALIACAO` | Permite ver a evolução |
| Meta sobrescrita | `META_DIETA` com `vigente_desde` | Dias antigos mantêm a meta da época |
| Histórico guarda só o nome da refeição | Cópia dos valores consumidos | Mudar um alimento não altera o passado |
| Recipientes e colheres separados | `UTENSILIO` com `tipo` | Têm os mesmos campos |

## Pontos em aberto

1. **Login:** o modelo supõe uma conta por pessoa. Falta decidir a forma de autenticação.
2. **Alimentos compartilhados:** hoje cada usuário cadastra os seus. Uma base comum (por exemplo, a tabela TACO) pediria `usuario_id` opcional em `ALIMENTO`.
3. **Colher cheia:** `g_por_colher_sopa` não existe na POC. Foi incluído porque o cálculo apenas por volume é impreciso.
4. **Dados sensíveis:** peso, medidas, fotos e áudio são dados pessoais, possivelmente de saúde. Vale definir consentimento, retenção e exclusão conforme a LGPD.
