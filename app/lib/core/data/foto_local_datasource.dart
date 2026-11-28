import 'dart:typed_data';

import 'package:sqflite_common/sqlite_api.dart';

import '../domain/foto.dart';

/// Leitura e gravação de fotos, compartilhada pelos repositórios.
class FotoLocalDatasource {
  static Foto _daLinha(Map<String, Object?> l) => Foto(
    id: l['id'] as int,
    alimentoId: l['alimento_id'] as int?,
    utensilioId: l['utensilio_id'] as int?,
    maquinaId: l['maquina_id'] as int?,
    registroRefeicaoId: l['registro_refeicao_id'] as int?,
    finalidade: FinalidadeFoto.values.byName(l['finalidade'] as String),
    dados: l['dados'] as Uint8List?,
    url: l['url'] as String?,
    criadoEm: DateTime.parse(l['criado_em'] as String),
  );

  /// Fotos agrupadas pelo dono indicado em [coluna].
  Future<Map<int, List<Foto>>> porDono(
    DatabaseExecutor db,
    String coluna,
  ) async {
    final linhas = await db.query(
      'foto',
      where: '$coluna IS NOT NULL',
      orderBy: 'id',
    );
    final mapa = <int, List<Foto>>{};
    for (final l in linhas) {
      mapa.putIfAbsent(l[coluna] as int, () => []).add(_daLinha(l));
    }
    return mapa;
  }

  Future<void> inserir(
    DatabaseExecutor db,
    String coluna,
    int donoId,
    List<Foto> fotos,
  ) async {
    for (final f in fotos) {
      await db.insert('foto', {
        coluna: donoId,
        'finalidade': f.finalidade.name,
        'dados': f.dados,
        'url': f.url,
        'criado_em': DateTime.now().toIso8601String(),
      });
    }
  }
}
