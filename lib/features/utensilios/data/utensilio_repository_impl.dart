import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/data/foto_local_datasource.dart';
import '../domain/utensilio.dart';
import '../domain/utensilio_repository.dart';

class UtensilioRepositoryImpl implements UtensilioRepository {
  UtensilioRepositoryImpl(this._db, this._fotos);

  final Database _db;
  final FotoLocalDatasource _fotos;

  @override
  Future<List<Utensilio>> listar() async {
    final fotos = await _fotos.porDono(_db, 'utensilio_id');
    final linhas = await _db.query('utensilio', orderBy: 'id');
    return [
      for (final l in linhas)
        Utensilio(
          id: l['id'] as int,
          usuarioId: l['usuario_id'] as int,
          tipo: TipoUtensilio.values.byName(l['tipo'] as String),
          nome: l['nome'] as String,
          comprimento: (l['comprimento_cm'] as num).toDouble(),
          largura: (l['largura_cm'] as num).toDouble(),
          altura: (l['altura_cm'] as num).toDouble(),
          capacidadeMl: (l['capacidade_ml'] as num).toDouble(),
          fotos: fotos[l['id']] ?? const [],
        ),
    ];
  }

  @override
  Future<int> salvar(Utensilio u) => _db.transaction((txn) async {
    final colunas = {
      'tipo': u.tipo.name,
      'nome': u.nome,
      'comprimento_cm': u.comprimento,
      'largura_cm': u.largura,
      'altura_cm': u.altura,
      'capacidade_ml': u.capacidadeMl,
    };
    if (u.id != null) {
      await txn.update(
        'utensilio',
        colunas,
        where: 'id = ?',
        whereArgs: [u.id],
      );
      return u.id!;
    }
    final id = await txn.insert('utensilio', {
      'usuario_id': u.usuarioId,
      ...colunas,
    });
    await _fotos.inserir(txn, 'utensilio_id', id, u.fotos);
    return id;
  });

  @override
  Future<void> excluir(int id) =>
      _db.delete('utensilio', where: 'id = ?', whereArgs: [id]);
}
