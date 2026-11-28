import 'dart:typed_data';

import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/data/dia_local_datasource.dart';
import '../../../core/data/foto_local_datasource.dart';
import '../../../core/domain/foto.dart';
import '../../../core/domain/usuario_local.dart';
import '../domain/dia.dart';
import '../domain/macros.dart';
import '../domain/refeicao.dart';
import '../domain/refeicao_repository.dart';
import '../domain/registro_refeicao.dart';

class RefeicaoRepositoryImpl implements RefeicaoRepository {
  RefeicaoRepositoryImpl(this._db, this._dias, this._fotos);

  final Database _db;
  final DiaLocalDatasource _dias;
  final FotoLocalDatasource _fotos;

  @override
  Future<List<Refeicao>> listar() async {
    final ligacoes = await _db.query('refeicao_alimento', orderBy: 'rowid');
    final linhas = await _db.query(
      'refeicao',
      where: 'ativa = 1',
      orderBy: 'ordem, id',
    );
    return [
      for (final l in linhas)
        Refeicao(
          id: l['id'] as int,
          usuarioId: l['usuario_id'] as int,
          nome: l['nome'] as String,
          percentualMeta: l['percentual_meta'] as int,
          ordem: l['ordem'] as int,
          alimentos: [
            for (final x in ligacoes.where((x) => x['refeicao_id'] == l['id']))
              RefeicaoAlimento(
                refeicaoId: x['refeicao_id'] as int,
                alimentoId: x['alimento_id'] as int,
                quantidade: (x['quantidade'] as num?)?.toDouble(),
              ),
          ],
        ),
    ];
  }

  Future<void> _gravarPercentuais(
    DatabaseExecutor txn,
    List<Refeicao> lista,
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

  /// A lista de refeições mudou: o dia de hoje passa a considerar a nova.
  Future<void> _atualizarPrevistas(DatabaseExecutor txn) async {
    await txn.update(
      'dia',
      {'refeicoes_previstas': await _dias.refeicoesAtivas(txn, usuarioLocal)},
      where: 'usuario_id = ? AND data = ?',
      whereArgs: [
        usuarioLocal,
        DateTime.now().toIso8601String().substring(0, 10),
      ],
    );
  }

  @override
  Future<void> adicionar(Refeicao nova, List<Refeicao> redistribuidas) =>
      _db.transaction((txn) async {
        await _gravarPercentuais(txn, redistribuidas);
        await txn.insert('refeicao', {
          'usuario_id': nova.usuarioId,
          'nome': nova.nome,
          'percentual_meta': nova.percentualMeta,
          'ordem': nova.ordem,
        });
        await _atualizarPrevistas(txn);
      });

  @override
  Future<void> excluir(
    int id,
    List<Refeicao> redistribuidas,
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
    await _atualizarPrevistas(txn);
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
  Future<Dia?> dia(String data) async {
    final linhas = await _db.query(
      'dia',
      where: 'usuario_id = ? AND data = ?',
      whereArgs: [usuarioLocal, data],
    );
    if (linhas.isEmpty) return null;
    final l = linhas.first;
    return Dia(
      id: l['id'] as int,
      usuarioId: l['usuario_id'] as int,
      data: l['data'] as String,
      refeicoesPrevistas: l['refeicoes_previstas'] as int,
      kcalGastaTreino: l['kcal_gasta_treino'] as int,
    );
  }

  @override
  Future<void> salvarKcalTreino(String data, int kcal) =>
      _db.transaction((txn) async {
        final id = await _dias.obterOuCriar(txn, usuarioLocal, data);
        await txn.update(
          'dia',
          {'kcal_gasta_treino': kcal},
          where: 'id = ?',
          whereArgs: [id],
        );
      });

  Macros _macros(Map<String, Object?> l) => Macros(
    kcal: (l['kcal'] as num).toDouble(),
    proteina: (l['proteina_g'] as num).toDouble(),
    carbo: (l['carbo_g'] as num).toDouble(),
    gordura: (l['gordura_g'] as num).toDouble(),
  );

  Map<String, Object?> _colunas(Macros m) => {
    'kcal': m.kcal,
    'proteina_g': m.proteina,
    'carbo_g': m.carbo,
    'gordura_g': m.gordura,
  };

  @override
  Future<List<RegistroRefeicao>> registrosDoDia(String data) async {
    final linhas = await _db.rawQuery(
      'SELECT r.* FROM registro_refeicao r JOIN dia d ON d.id = r.dia_id '
      'WHERE d.usuario_id = ? AND d.data = ? ORDER BY r.id',
      [usuarioLocal, data],
    );
    final saida = <RegistroRefeicao>[];
    for (final l in linhas) {
      final itens = await _db.query(
        'registro_item',
        where: 'registro_refeicao_id = ?',
        whereArgs: [l['id']],
        orderBy: 'id',
      );
      final fotos = await _db.query(
        'foto',
        where: 'registro_refeicao_id = ?',
        whereArgs: [l['id']],
        limit: 1,
      );
      saida.add(
        RegistroRefeicao(
          id: l['id'] as int,
          diaId: l['dia_id'] as int,
          refeicaoId: l['refeicao_id'] as int?,
          nomeRefeicao: l['nome_refeicao'] as String,
          origem: Origem.values.byName(l['origem'] as String),
          kcalExtraTreino: (l['kcal_extra_treino'] as num).toDouble(),
          pesoTotalPratoG: l['peso_total_prato_g'] as int?,
          total: _macros(l),
          concluidaEm: DateTime.parse(l['concluida_em'] as String),
          foto: fotos.isEmpty
              ? null
              : Foto(
                  finalidade: FinalidadeFoto.prato,
                  dados: fotos.first['dados'] as Uint8List?,
                ),
          itens: [
            for (final i in itens)
              RegistroItem(
                id: i['id'] as int,
                registroRefeicaoId: i['registro_refeicao_id'] as int,
                alimentoId: i['alimento_id'] as int?,
                descricao: i['descricao'] as String,
                quantidade: (i['quantidade'] as num).toDouble(),
                unidade: i['unidade'] as String,
                macros: _macros(i),
              ),
          ],
        ),
      );
    }
    return saida;
  }

  @override
  Future<void> registrar(String data, RegistroRefeicao r) =>
      _db.transaction((txn) async {
        final diaId = await _dias.obterOuCriar(txn, usuarioLocal, data);
        await txn.delete(
          'registro_refeicao',
          where: 'dia_id = ? AND refeicao_id = ?',
          whereArgs: [diaId, r.refeicaoId],
        );
        final id = await txn.insert('registro_refeicao', {
          'dia_id': diaId,
          'refeicao_id': r.refeicaoId,
          'nome_refeicao': r.nomeRefeicao,
          'origem': r.origem.name,
          'kcal_extra_treino': r.kcalExtraTreino,
          'peso_total_prato_g': r.pesoTotalPratoG,
          'concluida_em': r.concluidaEm.toIso8601String(),
          ..._colunas(r.total),
        });
        for (final i in r.itens) {
          await txn.insert('registro_item', {
            'registro_refeicao_id': id,
            'alimento_id': i.alimentoId,
            'descricao': i.descricao,
            'quantidade': i.quantidade,
            'unidade': i.unidade,
            ..._colunas(i.macros),
          });
        }
        if (r.foto != null) {
          await _fotos.inserir(txn, 'registro_refeicao_id', id, [r.foto!]);
        }
      });

  @override
  Future<void> removerRegistro(int id) =>
      _db.delete('registro_refeicao', where: 'id = ?', whereArgs: [id]);

  @override
  Future<List<ResumoDia>> resumoDosDias() async {
    final linhas = await _db.rawQuery(
      'SELECT d.data, d.refeicoes_previstas, d.kcal_gasta_treino, COUNT(r.id) AS n '
      'FROM dia d LEFT JOIN registro_refeicao r ON r.dia_id = d.id '
      'WHERE d.usuario_id = ? GROUP BY d.id ORDER BY d.data DESC',
      [usuarioLocal],
    );
    return [
      for (final l in linhas)
        ResumoDia(
          data: l['data'] as String,
          concluidas: l['n'] as int,
          previstas: l['refeicoes_previstas'] as int,
          kcalTreino: l['kcal_gasta_treino'] as int,
        ),
    ];
  }
}
