import 'package:sqflite_common/sqlite_api.dart';

const _modelo = {
  'A': ['Peito', 'Ombro', 'Tríceps'],
  'B': ['Costas', 'Bíceps'],
  'C': ['Pernas', 'Abdômen'],
};

// o primeiro trecho encontrado no nome do exercício define o grupo
const _grupoPorNome = {
  'tríceps': 'Tríceps',
  'puxada': 'Costas',
  'remada': 'Costas',
  'rosca': 'Bíceps',
  'scott': 'Bíceps',
  'agachamento': 'Pernas',
  'leg': 'Pernas',
  'cadeira': 'Pernas',
  'mesa': 'Pernas',
  'abdominal': 'Abdômen',
  'desenvolvimento': 'Ombro',
};

String _letraDe(String exercicio) {
  final nome = exercicio.toLowerCase();
  // o que não for reconhecido fica no peito (treino A)
  final grupo =
      _grupoPorNome.entries
          .where((e) => nome.contains(e.key))
          .firstOrNull
          ?.value ??
      'Peito';
  return _modelo.entries.firstWhere((e) => e.value.contains(grupo)).key;
}

/// Sem um treino separado, o alternador A/B/C não aparece. Divide os
/// exercícios que já existem, sem apagar nenhum.
Future<void> dividirExercicios(DatabaseExecutor db, int usuarioId) async {
  final planos = await db.query('plano_treino', where: 'ativo = 1', limit: 1);
  if (planos.isNotEmpty) return;
  final exercicios = await db.query(
    'exercicio',
    where: 'usuario_id = ? AND ativo = 1',
    whereArgs: [usuarioId],
  );
  if (exercicios.isEmpty) return;

  final grupos = {
    for (final g in await db.query('grupo_muscular'))
      g['nome'] as String: g['id'] as int,
  };
  final plano = await db.insert('plano_treino', {
    'usuario_id': usuarioId,
    'modelo': _modelo.keys.join(),
    'ativo': 1,
    'criado_em': DateTime.now().toIso8601String(),
  });
  final treinos = <String, int>{};
  for (final (i, e) in _modelo.entries.indexed) {
    treinos[e.key] = await db.insert('treino', {
      'plano_treino_id': plano,
      'letra': e.key,
      'posicao_fila': i,
    });
    for (final g in e.value) {
      await db.insert('treino_grupo', {
        'treino_id': treinos[e.key],
        'grupo_muscular_id': grupos[g],
      });
    }
  }
  for (final x in exercicios) {
    await db.update(
      'exercicio',
      {'treino_id': treinos[_letraDe(x['nome'] as String)]},
      where: 'id = ?',
      whereArgs: [x['id']],
    );
  }
}
