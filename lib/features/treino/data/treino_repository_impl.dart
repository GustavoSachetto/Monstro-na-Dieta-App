import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/data/dia_local_datasource.dart';
import '../../../core/data/foto_local_datasource.dart';
import '../../../core/domain/usuario_local.dart';
import '../domain/exercicio.dart';
import '../domain/grupo_muscular.dart';
import '../domain/maquina.dart';
import '../domain/modelos_treino.dart';
import '../domain/plano_treino.dart';
import '../domain/treino_repository.dart';

class TreinoRepositoryImpl implements TreinoRepository {
  TreinoRepositoryImpl(this._db, this._dias, this._fotos);

  final Database _db;
  final DiaLocalDatasource _dias;
  final FotoLocalDatasource _fotos;

  @override
  Future<List<GrupoMuscular>> grupos() async => [
    for (final l in await _db.query('grupo_muscular', orderBy: 'id'))
      GrupoMuscular(id: l['id'] as int, nome: l['nome'] as String),
  ];

  @override
  Future<List<Maquina>> maquinas() async {
    final porId = {for (final g in await grupos()) g.id: g};
    final fotos = await _fotos.porDono(_db, 'maquina_id');
    return [
      for (final l in await _db.query('maquina', orderBy: 'id'))
        Maquina(
          id: l['id'] as int,
          usuarioId: l['usuario_id'] as int,
          grupo: porId[l['grupo_muscular_id']]!,
          nome: l['nome'] as String,
          fotos: fotos[l['id']] ?? const [],
        ),
    ];
  }

  @override
  Future<void> salvarMaquina(Maquina m) => _db.transaction((txn) async {
    final id = await txn.insert('maquina', {
      'usuario_id': m.usuarioId,
      'grupo_muscular_id': m.grupo.id,
      'nome': m.nome,
    });
    await _fotos.inserir(txn, 'maquina_id', id, m.fotos);
  });

  @override
  Future<void> excluirMaquina(int id) =>
      _db.delete('maquina', where: 'id = ?', whereArgs: [id]);

  @override
  Future<PlanoTreino?> plano({required bool ativo}) async {
    final planos = await _db.query(
      'plano_treino',
      where: 'usuario_id = ? AND ativo = ?',
      whereArgs: [usuarioLocal, ativo ? 1 : 0],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (planos.isEmpty) return null;
    final p = planos.first;
    final porId = {for (final g in await grupos()) g.id: g};
    final treinos = <Treino>[];
    for (final t in await _db.query(
      'treino',
      where: 'plano_treino_id = ?',
      whereArgs: [p['id']],
      orderBy: 'posicao_fila, letra',
    )) {
      final ligacoes = await _db.query(
        'treino_grupo',
        where: 'treino_id = ?',
        whereArgs: [t['id']],
      );
      treinos.add(
        Treino(
          id: t['id'] as int,
          planoTreinoId: t['plano_treino_id'] as int,
          letra: t['letra'] as String,
          posicaoFila: t['posicao_fila'] as int,
          grupos: [for (final l in ligacoes) porId[l['grupo_muscular_id']]!],
        ),
      );
    }
    return PlanoTreino(
      id: p['id'] as int,
      usuarioId: p['usuario_id'] as int,
      modelo: p['modelo'] as String,
      ativo: p['ativo'] == 1,
      criadoEm: DateTime.parse(p['criado_em'] as String),
      treinos: treinos,
    );
  }

  Future<Map<String, int>> _inserirPlano(
    DatabaseExecutor txn,
    Map<String, List<String>> modelo,
    bool ativo,
  ) async {
    final idsGrupos = {
      for (final g in await txn.query('grupo_muscular'))
        g['nome'] as String: g['id'] as int,
    };
    final plano = await txn.insert('plano_treino', {
      'usuario_id': usuarioLocal,
      'modelo': modelo.keys.join(),
      'ativo': ativo ? 1 : 0,
      'criado_em': DateTime.now().toIso8601String(),
    });
    final treinos = <String, int>{};
    for (final (i, e) in modelo.entries.indexed) {
      treinos[e.key] = await txn.insert('treino', {
        'plano_treino_id': plano,
        'letra': e.key,
        'posicao_fila': i,
      });
      for (final g in e.value) {
        await txn.insert('treino_grupo', {
          'treino_id': treinos[e.key],
          'grupo_muscular_id': idsGrupos[g],
        });
      }
    }
    return treinos;
  }

  @override
  Future<void> salvarModelo(Map<String, List<String>> modelo) =>
      _db.transaction((txn) async {
        await txn.delete('plano_treino', where: 'ativo = 0');
        await _inserirPlano(txn, modelo, false);
      });

  @override
  Future<void> separar() async {
    final rascunho = (await plano(ativo: false))!;
    final catalogo = await maquinas();
    final letras = rascunho.treinos.toList()
      ..sort((a, b) => a.letra.compareTo(b.letra));
    final modelo = {
      for (final t in letras) t.letra: [for (final g in t.grupos) g.nome],
    };
    await _db.transaction((txn) async {
      // os planos antigos saem; o histórico fica nos exercícios, só desativados
      await txn.delete('plano_treino');
      final treinos = await _inserirPlano(txn, modelo, true);
      await txn.update('exercicio', {'ativo': 0});
      var ordem = 0;
      for (final e in modelo.entries) {
        for (final grupo in e.value) {
          for (final m in catalogo.where((m) => m.grupo.nome == grupo)) {
            await txn.insert('exercicio', {
              'usuario_id': usuarioLocal,
              'treino_id': treinos[e.key],
              'maquina_id': m.id,
              'nome': m.nome,
              'repeticao': repeticaoPadrao(grupo),
              'ordem': ordem++,
            });
          }
        }
      }
      await _inserirPlano(txn, modelo, false);
    });
  }

  @override
  Future<void> reordenarFila(List<String> letras) async {
    final ativo = await plano(ativo: true);
    if (ativo == null) return;
    await _db.transaction((txn) async {
      for (final (i, letra) in letras.indexed) {
        await txn.update(
          'treino',
          {'posicao_fila': i},
          where: 'plano_treino_id = ? AND letra = ?',
          whereArgs: [ativo.id, letra],
        );
      }
    });
  }

  @override
  Future<List<Exercicio>> exercicios() async => [
    for (final l in await _db.query(
      'exercicio',
      where: 'usuario_id = ? AND ativo = 1',
      whereArgs: [usuarioLocal],
      orderBy: 'ordem, id',
    ))
      Exercicio(
        id: l['id'] as int,
        usuarioId: l['usuario_id'] as int,
        treinoId: l['treino_id'] as int?,
        maquinaId: l['maquina_id'] as int?,
        nome: l['nome'] as String,
        repeticao: l['repeticao'] as String,
        demonstracaoUrl: l['demonstracao_url'] as String?,
        ordem: l['ordem'] as int,
      ),
  ];

  @override
  Future<void> salvarExercicio(Exercicio e) => _db.insert('exercicio', {
    'usuario_id': e.usuarioId,
    'treino_id': e.treinoId,
    'maquina_id': e.maquinaId,
    'nome': e.nome,
    'repeticao': e.repeticao,
    'ordem': e.ordem,
  });

  @override
  Future<void> excluirExercicio(int id) =>
      _db.update('exercicio', {'ativo': 0}, where: 'id = ?', whereArgs: [id]);

  @override
  Future<List<ExercicioConcluido>> concluidos(String data) async {
    final linhas = await _db.rawQuery(
      'SELECT c.* FROM exercicio_concluido c JOIN dia d ON d.id = c.dia_id '
      'WHERE d.usuario_id = ? AND d.data = ?',
      [usuarioLocal, data],
    );
    return [
      for (final l in linhas)
        ExercicioConcluido(
          diaId: l['dia_id'] as int,
          exercicioId: l['exercicio_id'] as int,
          concluidoEm: DateTime.parse(l['concluido_em'] as String),
        ),
    ];
  }

  @override
  Future<void> marcar(
    String data,
    int exercicioId, {
    required bool concluido,
  }) => _db.transaction((txn) async {
    final dia = await _dias.obterOuCriar(txn, usuarioLocal, data);
    if (concluido) {
      await txn.insert('exercicio_concluido', {
        'dia_id': dia,
        'exercicio_id': exercicioId,
        'concluido_em': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      await txn.delete(
        'exercicio_concluido',
        where: 'dia_id = ? AND exercicio_id = ?',
        whereArgs: [dia, exercicioId],
      );
    }
  });

  @override
  Future<Set<String>> diasComTreino() async {
    final linhas = await _db.rawQuery(
      'SELECT DISTINCT d.data FROM dia d JOIN exercicio_concluido c ON c.dia_id = d.id '
      'WHERE d.usuario_id = ?',
      [usuarioLocal],
    );
    return {for (final l in linhas) l['data'] as String};
  }
}
