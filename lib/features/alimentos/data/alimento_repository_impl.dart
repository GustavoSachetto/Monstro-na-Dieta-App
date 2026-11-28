import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/data/foto_local_datasource.dart';
import '../domain/alimento.dart';
import '../domain/alimento_repository.dart';

class AlimentoRepositoryImpl implements AlimentoRepository {
  AlimentoRepositoryImpl(this._db, this._fotos);

  final Database _db;
  final FotoLocalDatasource _fotos;

  @override
  Future<List<Alimento>> listar() async {
    final fotos = await _fotos.porDono(_db, 'alimento_id');
    final linhas = await _db.query('alimento', orderBy: 'id');
    return [
      for (final l in linhas)
        Alimento(
          id: l['id'] as int,
          usuarioId: l['usuario_id'] as int,
          nome: l['nome'] as String,
          qtdReferencia: (l['qtd_referencia'] as num).toDouble(),
          unidade: Unidade.values.byName(l['unidade'] as String),
          carbo: (l['carbo_g'] as num).toDouble(),
          gordura: (l['gordura_g'] as num).toDouble(),
          proteina: (l['proteina_g'] as num).toDouble(),
          kcal: (l['kcal'] as num).toDouble(),
          comprimento: (l['comprimento_cm'] as num?)?.toDouble(),
          largura: (l['largura_cm'] as num?)?.toDouble(),
          altura: (l['altura_cm'] as num?)?.toDouble(),
          gPorColherSopa: (l['g_por_colher_sopa'] as num?)?.toDouble(),
          ativo: l['ativo'] == 1,
          fotos: fotos[l['id']] ?? const [],
        ),
    ];
  }

  @override
  Future<int> salvar(Alimento a) => _db.transaction((txn) async {
    final colunas = {
      'nome': a.nome,
      'qtd_referencia': a.qtdReferencia,
      'unidade': a.unidade.name,
      'carbo_g': a.carbo,
      'gordura_g': a.gordura,
      'proteina_g': a.proteina,
      'kcal': a.kcal,
      'comprimento_cm': a.comprimento,
      'largura_cm': a.largura,
      'altura_cm': a.altura,
      'g_por_colher_sopa': a.gPorColherSopa,
    };
    if (a.id == null) {
      final id = await txn.insert('alimento', {
        'usuario_id': a.usuarioId,
        ...colunas,
      });
      await _fotos.inserir(txn, 'alimento_id', id, a.fotos);
      return id;
    }
    final antes = (await txn.query(
      'alimento',
      columns: ['unidade'],
      where: 'id = ?',
      whereArgs: [a.id],
    )).first;
    await txn.update('alimento', colunas, where: 'id = ?', whereArgs: [a.id]);
    // mudou a unidade: as quantidades escolhidas deixam de fazer sentido
    if (antes['unidade'] != a.unidade.name) {
      await txn.update(
        'refeicao_alimento',
        {'quantidade': null},
        where: 'alimento_id = ?',
        whereArgs: [a.id],
      );
    }
    return a.id!;
  });

  @override
  Future<void> excluir(int id) => _db.transaction((txn) async {
    await txn.delete(
      'refeicao_alimento',
      where: 'alimento_id = ?',
      whereArgs: [id],
    );
    await txn.update(
      'alimento',
      {'ativo': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  });
}
