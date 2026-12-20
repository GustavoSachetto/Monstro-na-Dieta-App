import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../../core/consts/app_consts.dart';
import '../../../../dia/data/datasource/local/dia_local_datasource.dart';
import '../../../../dia/data/model/dia_model.dart';
import '../../../../foto/data/datasource/local/foto_local_datasource.dart';
import '../../model/refeicao_model.dart';
import '../../model/registro_refeicao_model.dart';
import 'refeicao_local_datasource.dart';

@LazySingleton(as: RefeicaoLocalDataSource)
class RefeicaoLocalDataSourceImpl implements RefeicaoLocalDataSource {
  final Database _db;
  final DiaLocalDataSource _dias;
  final FotoLocalDataSource _fotos;

  RefeicaoLocalDataSourceImpl(this._db, this._dias, this._fotos);

  @override
  Future<List<RefeicaoModel>> listar() async {
    final ligacoes = await _db.query('refeicao_alimento', orderBy: 'rowid');
    final linhas = await _db.query(
      'refeicao',
      where: 'ativa = 1',
      orderBy: 'ordem, id',
    );
    return [
      for (final l in linhas)
        RefeicaoModel.fromMap(
          l,
          alimentos: [
            for (final x in ligacoes.where((x) => x['refeicao_id'] == l['id']))
              RefeicaoAlimentoModel.fromMap(x),
          ],
        ),
    ];
  }

  Future<void> _gravarPercentuais(
    DatabaseExecutor txn,
    List<RefeicaoModel> lista,
  ) async {
    for (final r in lista) {
      await txn.update(
        'refeicao',
        {'percentual_meta': r.percentualMeta},
        where: 'id = ?',
        whereArgs: [r.id],
      );
    }
  }

  @override
  Future<void> adicionar(
    RefeicaoModel nova,
    List<RefeicaoModel> redistribuidas,
  ) => _db.transaction((txn) async {
    await _gravarPercentuais(txn, redistribuidas);
    await txn.insert('refeicao', nova.toMap());
    await _dias.atualizarPrevistasDeHoje(txn, usuarioLocal);
  });

  @override
  Future<void> excluir(
    int id,
    List<RefeicaoModel> redistribuidas,
  ) => _db.transaction((txn) async {
    await txn.delete(
      'registro_refeicao',
      where:
          'refeicao_id = ? AND dia_id IN (SELECT id FROM dia WHERE data = ?)',
      whereArgs: [id, DateTime.now().toIso8601String().substring(0, 10)],
    );
    await txn.update(
      'refeicao',
      {'ativa': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    await _gravarPercentuais(txn, redistribuidas);
    await _dias.atualizarPrevistasDeHoje(txn, usuarioLocal);
  });

  @override
  Future<void> reordenar(List<int> ids) => _db.transaction((txn) async {
    for (final (i, id) in ids.indexed) {
      await txn.update(
        'refeicao',
        {'ordem': i},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  });

  @override
  Future<void> adicionarAlimento(int refeicaoId, int alimentoId) => _db.insert(
    'refeicao_alimento',
    {'refeicao_id': refeicaoId, 'alimento_id': alimentoId},
    conflictAlgorithm: ConflictAlgorithm.ignore,
  );

  @override
  Future<void> removerAlimento(int refeicaoId, int alimentoId) => _db.delete(
    'refeicao_alimento',
    where: 'refeicao_id = ? AND alimento_id = ?',
    whereArgs: [refeicaoId, alimentoId],
  );

  @override
  Future<void> definirQuantidade(
    int refeicaoId,
    int alimentoId,
    double? quantidade,
  ) => _db.update(
    'refeicao_alimento',
    {'quantidade': quantidade},
    where: 'refeicao_id = ? AND alimento_id = ?',
    whereArgs: [refeicaoId, alimentoId],
  );

  @override
  Future<DiaModel?> dia(String data) => _dias.porData(_db, usuarioLocal, data);

  @override
  Future<void> salvarKcalTreino(String data, int kcal) => _db.transaction(
    (txn) => _dias.salvarKcalTreino(txn, usuarioLocal, data, kcal),
  );

  @override
  Future<List<RegistroRefeicaoModel>> registrosDoDia(String data) async {
    final linhas = await _db.rawQuery(
      'SELECT r.* FROM registro_refeicao r JOIN dia d ON d.id = r.dia_id '
      'WHERE d.usuario_id = ? AND d.data = ? ORDER BY r.id',
      [usuarioLocal, data],
    );
    final saida = <RegistroRefeicaoModel>[];
    for (final l in linhas) {
      final itens = await _db.query(
        'registro_item',
        where: 'registro_refeicao_id = ?',
        whereArgs: [l['id']],
        orderBy: 'id',
      );
      saida.add(
        RegistroRefeicaoModel.fromMap(
          l,
          itens: [for (final i in itens) RegistroItemModel.fromMap(i)],
          foto: await _fotos.primeiraDoRegistro(_db, l['id'] as int),
        ),
      );
    }
    return saida;
  }

  @override
  Future<void> registrar(String data, RegistroRefeicaoModel r) =>
      _db.transaction((txn) async {
        final diaId = await _dias.obterOuCriar(txn, usuarioLocal, data);
        await txn.delete(
          'registro_refeicao',
          where: 'dia_id = ? AND refeicao_id = ?',
          whereArgs: [diaId, r.refeicaoId],
        );
        final id = await txn.insert('registro_refeicao', r.toMap(diaId));
        for (final i in r.itens) {
          await txn.insert('registro_item', i.toMap(id));
        }
        if (r.foto != null) {
          await _fotos.inserir(txn, 'registro_refeicao_id', id, [r.foto!]);
        }
      });

  @override
  Future<void> removerRegistro(int id) =>
      _db.delete('registro_refeicao', where: 'id = ?', whereArgs: [id]);

  @override
  Future<List<ResumoDiaModel>> resumoDosDias() =>
      _dias.resumos(_db, usuarioLocal);
}
