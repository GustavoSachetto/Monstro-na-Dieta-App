import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/domain/usuario_local.dart';
import '../domain/avaliacao.dart';
import '../domain/dieta_repository.dart';
import '../domain/meta_dieta.dart';
import '../domain/usuario.dart';

class DietaRepositoryImpl implements DietaRepository {
  DietaRepositoryImpl(this._db);

  final Database _db;

  @override
  Future<Usuario> obterUsuario() async {
    final l = (await _db.query(
      'usuario',
      where: 'id = ?',
      whereArgs: [usuarioLocal],
    )).first;
    return Usuario(
      id: l['id'] as int,
      nome: l['nome'] as String,
      email: l['email'] as String?,
      sexo: l['sexo'] as String,
      dataNascimento: DateTime.parse(l['data_nascimento'] as String),
      criadoEm: DateTime.parse(l['criado_em'] as String),
    );
  }

  @override
  Future<void> salvarUsuario(Usuario u) => _db.update(
    'usuario',
    {
      'nome': u.nome,
      'email': u.email,
      'sexo': u.sexo,
      'data_nascimento': u.dataNascimento.toIso8601String().substring(0, 10),
    },
    where: 'id = ?',
    whereArgs: [u.id],
  );

  @override
  Future<Avaliacao> ultimaAvaliacao() async {
    final l = (await _db.query(
      'avaliacao',
      where: 'usuario_id = ?',
      whereArgs: [usuarioLocal],
      orderBy: 'data DESC',
      limit: 1,
    )).first;
    return Avaliacao(
      id: l['id'] as int,
      usuarioId: l['usuario_id'] as int,
      data: l['data'] as String,
      alturaCm: (l['altura_cm'] as num).toDouble(),
      pesoKg: (l['peso_kg'] as num).toDouble(),
    );
  }

  @override
  Future<void> salvarAvaliacao(Avaliacao a) => _db.insert('avaliacao', {
    'usuario_id': a.usuarioId,
    'data': a.data,
    'altura_cm': a.alturaCm,
    'peso_kg': a.pesoKg,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<MetaDieta> metaAtual() async {
    final l = (await _db.query(
      'meta_dieta',
      where: 'usuario_id = ?',
      whereArgs: [usuarioLocal],
      orderBy: 'vigente_desde DESC',
      limit: 1,
    )).first;
    double d(String c) => (l[c] as num).toDouble();
    return MetaDieta(
      id: l['id'] as int,
      usuarioId: l['usuario_id'] as int,
      vigenteDesde: l['vigente_desde'] as String,
      objetivo: Objetivo.values.byName(l['objetivo'] as String),
      biotipo: Biotipo.values.byName(l['biotipo'] as String),
      pesoObjetivoKg: d('peso_objetivo_kg'),
      proteinaGKg: d('proteina_g_kg'),
      carboGKg: d('carbo_g_kg'),
      gorduraGKg: d('gordura_g_kg'),
      proteinaG: l['proteina_g'] as int,
      carboG: l['carbo_g'] as int,
      gorduraG: l['gordura_g'] as int,
      kcal: l['kcal'] as int,
    );
  }

  @override
  Future<void> salvarMeta(MetaDieta m) => _db.insert('meta_dieta', {
    'usuario_id': m.usuarioId,
    'vigente_desde': m.vigenteDesde,
    'objetivo': m.objetivo.name,
    'biotipo': m.biotipo.name,
    'peso_objetivo_kg': m.pesoObjetivoKg,
    'proteina_g_kg': m.proteinaGKg,
    'carbo_g_kg': m.carboGKg,
    'gordura_g_kg': m.gorduraGKg,
    'proteina_g': m.proteinaG,
    'carbo_g': m.carboG,
    'gordura_g': m.gorduraG,
    'kcal': m.kcal,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}
