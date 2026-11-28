import 'package:sqflite_common/sqlite_api.dart';

import '../domain/diario_alteracoes.dart';

/// Log de desfazer com gatilhos temporários do SQLite: cada linha criada,
/// alterada ou apagada gera o comando que a devolve ao que era.
class DiarioSqlite implements DiarioAlteracoes {
  DiarioSqlite(this._db);

  final Database _db;

  /// Tabelas de dados do usuário. Chat e sessão ficam de fora.
  static const _tabelas = [
    'usuario', 'avaliacao', 'meta_dieta', 'alimento', 'utensilio', 'maquina', //
    'refeicao',
    'refeicao_alimento',
    'dia',
    'registro_refeicao',
    'registro_item',
    'foto', 'plano_treino', 'treino', 'treino_grupo', 'exercicio',
    'exercicio_concluido',
  ];

  Future<void> _ligar() async {
    // sem isto, o INSERT OR REPLACE apaga a linha antiga sem disparar o gatilho
    await _db.execute('PRAGMA recursive_triggers = ON');
    await _db.execute(
      'CREATE TEMP TABLE IF NOT EXISTS diario (seq INTEGER PRIMARY KEY, sql TEXT)',
    );
    await _db.delete('diario');
    for (final t in _tabelas) {
      final colunas = [
        for (final c in await _db.rawQuery('PRAGMA table_info($t)'))
          c['name'] as String,
      ];
      // sem coluna id, o rowid precisa ser preservado à parte
      final comRowid = !colunas.contains('id');
      final nomes = [if (comRowid) 'rowid', ...colunas].join(', ');
      final valoresAntigos = [
        if (comRowid) 'quote(old.rowid)',
        for (final c in colunas) 'quote(old.$c)',
      ].join(" || ',' || ");
      final atribuicoes = colunas
          .map((c) => "'$c=' || quote(old.$c)")
          .join(" || ',' || ");

      Future<void> gatilho(String evento, String comando) => _db.execute(
        'CREATE TEMP TRIGGER diario_${t}_$evento AFTER $evento ON $t '
        'BEGIN INSERT INTO diario (sql) VALUES ($comando); END',
      );
      await _db.execute('DROP TRIGGER IF EXISTS diario_${t}_INSERT');
      await _db.execute('DROP TRIGGER IF EXISTS diario_${t}_UPDATE');
      await _db.execute('DROP TRIGGER IF EXISTS diario_${t}_DELETE');
      await gatilho('INSERT', "'DELETE FROM $t WHERE rowid=' || new.rowid");
      await gatilho(
        'UPDATE',
        "'UPDATE $t SET ' || $atribuicoes || ' WHERE rowid=' || old.rowid",
      );
      await gatilho(
        'DELETE',
        "'INSERT INTO $t ($nomes) VALUES (' || $valoresAntigos || ')'",
      );
    }
  }

  Future<void> _desligar() async {
    await _db.execute('PRAGMA recursive_triggers = OFF');
    for (final t in _tabelas) {
      for (final evento in ['INSERT', 'UPDATE', 'DELETE']) {
        await _db.execute('DROP TRIGGER IF EXISTS diario_${t}_$evento');
      }
    }
  }

  /// Comandos do mais novo para o mais antigo, a ordem em que são revertidos.
  Future<List<String>> _lido() async => [
    for (final l in await _db.query('diario', orderBy: 'seq DESC'))
      l['sql'] as String,
  ];

  @override
  Future<List<String>> gravar(Future<void> Function() acao) async {
    await _ligar();
    try {
      await acao();
    } catch (_) {
      await _desligar();
      await desfazer(await _lido());
      rethrow;
    }
    await _desligar();
    return _lido();
  }

  @override
  Future<void> desfazer(List<String> registro) => _db.transaction((txn) async {
    // as chaves estrangeiras só são conferidas no fim
    await txn.execute('PRAGMA defer_foreign_keys = ON');
    for (final sql in registro) {
      await txn.execute(sql);
    }
  });
}
