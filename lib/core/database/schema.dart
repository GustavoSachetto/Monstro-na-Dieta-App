/// Tabelas do `planejamento/DER.md`, com ids sequenciais.
/// Diferenças para o SQLite local: `foto.dados` (bytes) e `ativo` em alimento,
/// para excluir sem apagar o histórico.
const _pk = 'id INTEGER PRIMARY KEY AUTOINCREMENT';

const criarLogEvento = '''CREATE TABLE log_evento (
  id_evento TEXT PRIMARY KEY, data_hora TEXT NOT NULL, nivel TEXT NOT NULL,
  categoria TEXT NOT NULL, mensagem TEXT NOT NULL, requisicao TEXT,
  atributos TEXT NOT NULL, erro_tipo TEXT, erro_tratado INTEGER,
  id_sessao TEXT NOT NULL, enviado INTEGER NOT NULL DEFAULT 0)''';

const criarSessao = '''CREATE TABLE sessao (
     usuario_id INTEGER NOT NULL REFERENCES usuario(id), email TEXT NOT NULL,
     provedor TEXT NOT NULL, criada_em TEXT NOT NULL)''';

/// O áudio vai em pedaços: o Android não lê linhas acima de 2 MB.
const criarMensagemAudio = '''CREATE TABLE mensagem_audio (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mensagem_id INTEGER NOT NULL REFERENCES mensagem_chat(id) ON DELETE CASCADE,
  parte INTEGER NOT NULL, mime TEXT NOT NULL, dados BLOB NOT NULL)''';

const criarMensagemSuporte = '''CREATE TABLE mensagem_suporte (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  usuario_id INTEGER NOT NULL REFERENCES usuario(id) ON DELETE CASCADE,
  do_usuario INTEGER NOT NULL, texto TEXT NOT NULL, criado_em TEXT NOT NULL)''';

/// Escolhas do aparelho, como já ter visto o tutorial.
const criarPreferencia =
    'CREATE TABLE preferencia (chave TEXT PRIMARY KEY, valor TEXT NOT NULL)';

const criarResumo = '''CREATE TABLE resumo_conversa (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  usuario_id INTEGER NOT NULL REFERENCES usuario(id) ON DELETE CASCADE,
  texto TEXT NOT NULL, ate_mensagem_id INTEGER NOT NULL, criado_em TEXT NOT NULL)''';

const criarMensagemFoto = '''CREATE TABLE mensagem_foto (
     id INTEGER PRIMARY KEY AUTOINCREMENT,
     mensagem_id INTEGER NOT NULL REFERENCES mensagem_chat(id) ON DELETE CASCADE,
     dados BLOB NOT NULL)''';

const criarTabelas = <String>[
  '''CREATE TABLE usuario ($_pk, nome TEXT NOT NULL, email TEXT UNIQUE,
     sexo TEXT NOT NULL, data_nascimento TEXT NOT NULL, criado_em TEXT NOT NULL)''',
  '''CREATE TABLE avaliacao ($_pk, usuario_id INTEGER NOT NULL REFERENCES usuario(id),
     data TEXT NOT NULL, altura_cm REAL NOT NULL, peso_kg REAL NOT NULL, UNIQUE (usuario_id, data))''',
  '''CREATE TABLE meta_dieta ($_pk, usuario_id INTEGER NOT NULL REFERENCES usuario(id),
     vigente_desde TEXT NOT NULL, objetivo TEXT NOT NULL, biotipo TEXT NOT NULL,
     peso_objetivo_kg REAL NOT NULL, proteina_g_kg REAL NOT NULL, carbo_g_kg REAL NOT NULL,
     gordura_g_kg REAL NOT NULL, proteina_g INTEGER NOT NULL, carbo_g INTEGER NOT NULL,
     gordura_g INTEGER NOT NULL, kcal INTEGER NOT NULL, UNIQUE (usuario_id, vigente_desde))''',
  '''CREATE TABLE alimento ($_pk, usuario_id INTEGER NOT NULL REFERENCES usuario(id),
     nome TEXT NOT NULL, qtd_referencia REAL NOT NULL, unidade TEXT NOT NULL,
     carbo_g REAL NOT NULL, gordura_g REAL NOT NULL, proteina_g REAL NOT NULL, kcal REAL NOT NULL,
     comprimento_cm REAL, largura_cm REAL, altura_cm REAL, g_por_colher_sopa REAL,
     ativo INTEGER NOT NULL DEFAULT 1)''',
  '''CREATE TABLE utensilio ($_pk, usuario_id INTEGER NOT NULL REFERENCES usuario(id),
     tipo TEXT NOT NULL, nome TEXT NOT NULL, comprimento_cm REAL NOT NULL,
     largura_cm REAL NOT NULL, altura_cm REAL NOT NULL, capacidade_ml REAL NOT NULL)''',
  'CREATE TABLE grupo_muscular ($_pk, nome TEXT NOT NULL UNIQUE)',
  '''CREATE TABLE maquina ($_pk, usuario_id INTEGER NOT NULL REFERENCES usuario(id),
     grupo_muscular_id INTEGER NOT NULL REFERENCES grupo_muscular(id), nome TEXT NOT NULL)''',
  '''CREATE TABLE refeicao ($_pk, usuario_id INTEGER NOT NULL REFERENCES usuario(id),
     nome TEXT NOT NULL, percentual_meta INTEGER NOT NULL, ordem INTEGER NOT NULL,
     ativa INTEGER NOT NULL DEFAULT 1)''',
  '''CREATE TABLE refeicao_alimento (
     refeicao_id INTEGER NOT NULL REFERENCES refeicao(id) ON DELETE CASCADE,
     alimento_id INTEGER NOT NULL REFERENCES alimento(id), quantidade REAL, PRIMARY KEY (refeicao_id, alimento_id))''',
  '''CREATE TABLE dia ($_pk, usuario_id INTEGER NOT NULL REFERENCES usuario(id),
     data TEXT NOT NULL, refeicoes_previstas INTEGER NOT NULL,
     kcal_gasta_treino INTEGER NOT NULL DEFAULT 0, UNIQUE (usuario_id, data))''',
  '''CREATE TABLE registro_refeicao ($_pk, dia_id INTEGER NOT NULL REFERENCES dia(id) ON DELETE CASCADE,
     refeicao_id INTEGER REFERENCES refeicao(id), nome_refeicao TEXT NOT NULL, origem TEXT NOT NULL,
     kcal_extra_treino REAL NOT NULL DEFAULT 0, peso_total_prato_g INTEGER, kcal REAL NOT NULL,
     proteina_g REAL NOT NULL, carbo_g REAL NOT NULL, gordura_g REAL NOT NULL, concluida_em TEXT NOT NULL)''',
  '''CREATE TABLE registro_item ($_pk,
     registro_refeicao_id INTEGER NOT NULL REFERENCES registro_refeicao(id) ON DELETE CASCADE,
     alimento_id INTEGER REFERENCES alimento(id), descricao TEXT NOT NULL, quantidade REAL NOT NULL,
     unidade TEXT NOT NULL, kcal REAL NOT NULL, proteina_g REAL NOT NULL, carbo_g REAL NOT NULL,
     gordura_g REAL NOT NULL)''',
  '''CREATE TABLE foto ($_pk, alimento_id INTEGER REFERENCES alimento(id) ON DELETE CASCADE,
     utensilio_id INTEGER REFERENCES utensilio(id) ON DELETE CASCADE,
     maquina_id INTEGER REFERENCES maquina(id) ON DELETE CASCADE,
     registro_refeicao_id INTEGER REFERENCES registro_refeicao(id) ON DELETE CASCADE,
     finalidade TEXT NOT NULL, dados BLOB, url TEXT, criado_em TEXT NOT NULL,
     CHECK ((alimento_id IS NOT NULL) + (utensilio_id IS NOT NULL) +
            (maquina_id IS NOT NULL) + (registro_refeicao_id IS NOT NULL) = 1))''',
  '''CREATE TABLE plano_treino ($_pk, usuario_id INTEGER NOT NULL REFERENCES usuario(id),
     modelo TEXT NOT NULL, ativo INTEGER NOT NULL, criado_em TEXT NOT NULL)''',
  '''CREATE TABLE treino ($_pk, plano_treino_id INTEGER NOT NULL REFERENCES plano_treino(id) ON DELETE CASCADE,
     letra TEXT NOT NULL, posicao_fila INTEGER NOT NULL)''',
  '''CREATE TABLE treino_grupo (treino_id INTEGER NOT NULL REFERENCES treino(id) ON DELETE CASCADE,
     grupo_muscular_id INTEGER NOT NULL REFERENCES grupo_muscular(id),
     PRIMARY KEY (treino_id, grupo_muscular_id))''',
  '''CREATE TABLE exercicio ($_pk, usuario_id INTEGER NOT NULL REFERENCES usuario(id),
     treino_id INTEGER REFERENCES treino(id) ON DELETE SET NULL,
     maquina_id INTEGER REFERENCES maquina(id) ON DELETE SET NULL,
     nome TEXT NOT NULL, repeticao TEXT NOT NULL, demonstracao_url TEXT, ordem INTEGER NOT NULL,
     ativo INTEGER NOT NULL DEFAULT 1)''',
  '''CREATE TABLE exercicio_concluido (dia_id INTEGER NOT NULL REFERENCES dia(id) ON DELETE CASCADE,
     exercicio_id INTEGER NOT NULL REFERENCES exercicio(id), concluido_em TEXT NOT NULL,
     PRIMARY KEY (dia_id, exercicio_id))''',
  '''CREATE TABLE mensagem_chat ($_pk, usuario_id INTEGER NOT NULL REFERENCES usuario(id),
     autor TEXT NOT NULL, tipo TEXT NOT NULL, conteudo TEXT NOT NULL, audio_url TEXT,
     duracao_seg INTEGER, criado_em TEXT NOT NULL)''',
  criarMensagemFoto,
  '''CREATE TABLE acao_proposta ($_pk,
     mensagem_id INTEGER NOT NULL UNIQUE REFERENCES mensagem_chat(id) ON DELETE CASCADE,
     tipo TEXT NOT NULL, parametros TEXT NOT NULL, status TEXT NOT NULL, respondida_em TEXT, desfazer TEXT)''',
  criarSessao,
  criarResumo,
  criarMensagemAudio,
  criarMensagemSuporte,
  criarPreferencia,
  criarLogEvento,
];
