import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../../core/consts/app_consts.dart';
import '../../../../dia/data/datasource/local/dia_local_datasource.dart';
import '../../../../foto/data/datasource/local/foto_local_datasource.dart';
import '../../../domain/entity/exercicio_do_modelo.dart';
import '../../model/treino_models.dart';
import 'treino_local_datasource.dart';

@LazySingleton(as: TreinoLocalDataSource)
class TreinoLocalDataSourceImpl implements TreinoLocalDataSource {
  final Database _db;
  final DiaLocalDataSource _dias;
  final FotoLocalDataSource _fotos;

  TreinoLocalDataSourceImpl(this._db, this._dias, this._fotos);

  @override
  Future<List<GrupoMuscularModel>> grupos() async => [
    for (final l in await _db.query('grupo_muscular', orderBy: 'id'))
      GrupoMuscularModel.fromMap(l),
  ];

  @override
  Future<List<MaquinaModel>> maquinas() async {
    final fotos = await _fotos.porDono(_db, 'maquina_id');
    return [
      for (final l in await _db.query('maquina', orderBy: 'id'))
        MaquinaModel.fromMap(l, fotos: fotos[l['id']] ?? const []),
    ];
  }

  @override
  Future<void> salvarMaquina(MaquinaModel m) => _db.transaction((txn) async {
    final id = await txn.insert('maquina', m.toMap());
    await _fotos.inserir(txn, 'maquina_id', id, m.fotos);
  });

  @override
  Future<void> excluirMaquina(int id) =>
      _db.delete('maquina', where: 'id = ?', whereArgs: [id]);

  @override
  Future<PlanoTreinoModel?> plano({required bool ativo}) async {
    final planos = await _db.query(
      'plano_treino',
      where: 'usuario_id = ? AND ativo = ?',
      whereArgs: [usuarioLocal, ativo ? 1 : 0],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (planos.isEmpty) return null;
    final p = planos.first;
    final treinos = <TreinoModel>[];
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
        TreinoModel.fromMap(
          t,
          grupoIds: [for (final l in ligacoes) l['grupo_muscular_id'] as int],
        ),
      );
    }
    return PlanoTreinoModel.fromMap(p, treinos: treinos);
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
  Future<void> separar(
    Map<String, List<String>> modelo,
    List<ExercicioDoModelo> exercicios,
  ) => _db.transaction((txn) async {
    await txn.delete('plano_treino');
    final treinos = await _inserirPlano(txn, modelo, true);
    await txn.update('exercicio', {'ativo': 0});
    for (final e in exercicios) {
      await txn.insert('exercicio', {
        'usuario_id': usuarioLocal,
        'treino_id': treinos[e.letra],
        'maquina_id': e.maquinaId,
        'nome': e.nome,
        'repeticao': e.repeticao,
        'ordem': e.ordem,
      });
    }
    await _inserirPlano(txn, modelo, false);
  });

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
  Future<List<ExercicioModel>> exercicios() async => [
    for (final l in await _db.query(
      'exercicio',
      where: 'usuario_id = ? AND ativo = 1',
      whereArgs: [usuarioLocal],
      orderBy: 'ordem, id',
    ))
      ExercicioModel.fromMap(l),
  ];

  @override
  Future<void> salvarExercicio(ExercicioModel e) =>
      _db.insert('exercicio', e.toMap());

  @override
  Future<void> excluirExercicio(int id) =>
      _db.update('exercicio', {'ativo': 0}, where: 'id = ?', whereArgs: [id]);

  @override
  Future<List<ExercicioConcluidoModel>> concluidos(String data) async {
    final linhas = await _db.rawQuery(
      'SELECT c.* FROM exercicio_concluido c JOIN dia d ON d.id = c.dia_id '
      'WHERE d.usuario_id = ? AND d.data = ?',
      [usuarioLocal, data],
    );
    return [for (final l in linhas) ExercicioConcluidoModel.fromMap(l)];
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
