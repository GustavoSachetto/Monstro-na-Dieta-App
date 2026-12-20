import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../entity/evento_log.dart';
import '../entity/nivel_log.dart';
import '../entity/requisicao_log.dart';
import 'log_local_datasource.dart';

@LazySingleton(as: LogLocalDataSource)
class LogLocalDataSourceImpl implements LogLocalDataSource {
  final Database _db;

  LogLocalDataSourceImpl(this._db);

  @override
  Future<void> inserir(EventoLog e) => _db.insert('log_evento', {
    'id_evento': e.id,
    'data_hora': e.dataHora.toUtc().toIso8601String(),
    'nivel': e.nivel.name,
    'categoria': e.categoria,
    'mensagem': e.mensagem,
    'requisicao': e.requisicao == null
        ? null
        : jsonEncode(e.requisicao!.toJson()),
    'atributos': jsonEncode(e.atributos, toEncodable: (o) => '$o'),
    'erro_tipo': e.erro?.tipo,
    'erro_tratado': e.erro == null ? null : (e.erro!.tratado ? 1 : 0),
    'id_sessao': e.idSessao,
    'enviado': 0,
  });

  @override
  Future<List<EventoLog>> listar({
    NivelLog? nivel,
    bool soPendentes = false,
    int? limite,
  }) async {
    final filtros = [
      if (nivel != null) 'nivel = ?',
      if (soPendentes) 'enviado = 0',
    ];
    final linhas = await _db.query(
      'log_evento',
      where: filtros.isEmpty ? null : filtros.join(' AND '),
      whereArgs: nivel == null ? null : [nivel.name],
      orderBy: 'data_hora ASC',
      limit: limite,
    );
    return [for (final l in linhas) _ler(l)];
  }

  EventoLog _ler(Map<String, Object?> l) => EventoLog(
    id: l['id_evento'] as String,
    dataHora: DateTime.parse(l['data_hora'] as String),
    nivel: NivelLog.ler(l['nivel'] as String),
    categoria: l['categoria'] as String,
    mensagem: l['mensagem'] as String,
    requisicao: l['requisicao'] == null
        ? null
        : RequisicaoLog.fromJson(
            (jsonDecode(l['requisicao'] as String) as Map)
                .cast<String, Object?>(),
          ),
    atributos: (jsonDecode(l['atributos'] as String) as Map)
        .cast<String, Object?>(),
    erro: l['erro_tipo'] == null
        ? null
        : ErroLog(
            tipo: l['erro_tipo'] as String,
            tratado: l['erro_tratado'] == 1,
          ),
    idSessao: l['id_sessao'] as String,
  );

  @override
  Future<void> marcarEnviados(Iterable<String> ids) async {
    final lista = ids.toList();
    if (lista.isEmpty) return;
    await _db.update(
      'log_evento',
      {'enviado': 1},
      where: 'id_evento IN (${List.filled(lista.length, '?').join(',')})',
      whereArgs: lista,
    );
  }

  @override
  Future<void> removerAntesDe(DateTime data) => _db.delete(
    'log_evento',
    where: 'data_hora < ?',
    whereArgs: [data.toUtc().toIso8601String()],
  );

  @override
  Future<void> manterNoMaximo(int quantidade) => _db.rawDelete(
    'DELETE FROM log_evento WHERE id_evento NOT IN '
    '(SELECT id_evento FROM log_evento ORDER BY data_hora DESC LIMIT ?)',
    [quantidade],
  );
}
