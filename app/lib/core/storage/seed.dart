import 'package:sqflite_common/sqlite_api.dart';

import '../../features/assistente/domain/prompts.dart';
import '../utils/datas.dart';
import 'divisao_inicial.dart';

/// Dados de exemplo da POC, gravados só quando o banco é criado.
Future<void> semear(DatabaseExecutor db) async {
  final agora = DateTime.now();
  final hoje = chaveDia(agora);

  final usuario = await db.insert('usuario', {
    'nome': 'Gustavo',
    'sexo': 'M',
    'data_nascimento': chaveDia(
      DateTime(agora.year - 30, agora.month, agora.day),
    ),
    'criado_em': agora.toIso8601String(),
  });
  await db.insert('avaliacao', {
    'usuario_id': usuario,
    'data': hoje,
    'altura_cm': 175,
    'peso_kg': 82,
  });
  await db.insert('meta_dieta', {
    'usuario_id': usuario,
    'vigente_desde': hoje,
    'objetivo': 'custom',
    'biotipo': 'meso',
    'peso_objetivo_kg': 76,
    'proteina_g_kg': 1.83,
    'carbo_g_kg': 2.68,
    'gordura_g_kg': 0.73,
    'proteina_g': 150,
    'carbo_g': 220,
    'gordura_g': 60,
    'kcal': 2020,
  });

  // nome, quantidade, unidade, carbo, gordura, proteína, kcal, [comprimento, largura, altura]
  const alimentos =
      <(String, double, String, double, double, double, double, List<double>?)>[
        ('Arroz cozido', 100, 'g', 28, 0.3, 2.7, 128, [8, 6, 2.5]),
        ('Feijão cozido', 100, 'g', 14, 0.5, 4.8, 76, [7, 6, 2.5]),
        ('Peito de frango', 100, 'g', 0, 3.6, 31, 163, [10, 7, 1.5]),
        ('Ovo cozido', 1, 'unidade', 0.6, 5.3, 6.3, 78, null),
        ('Pão integral', 1, 'unidade', 12, 1, 3, 70, null),
        ('Banana', 1, 'unidade', 23, 0.3, 1.1, 90, null),
        ('Aveia', 30, 'g', 17, 2.2, 4.3, 118, [6, 6, 2]),
        ('Leite desnatado', 200, 'ml', 10, 0.2, 6.8, 70, [6, 6, 5.6]),
        ('Brócolis', 100, 'g', 7, 0.4, 2.4, 35, [10, 8, 4]),
        ('Azeite', 10, 'ml', 0, 9, 0, 81, [3, 3, 1.1]),
        ('Batata-doce cozida', 100, 'g', 18.4, 0.1, 0.6, 77, null),
        ('Maçã', 1, 'unidade', 19, 0.2, 0.4, 72, null),
        ('Iogurte natural', 170, 'g', 8, 5, 7, 105, null),
        ('Patinho moído', 100, 'g', 0, 7, 36, 219, null),
      ];
  final ids = <String, int>{};
  for (final (nome, qtd, un, c, g, p, k, dim) in alimentos) {
    ids[nome] = await db.insert('alimento', {
      'usuario_id': usuario,
      'nome': nome,
      'qtd_referencia': qtd,
      'unidade': un,
      'carbo_g': c,
      'gordura_g': g,
      'proteina_g': p,
      'kcal': k,
      'comprimento_cm': dim?[0],
      'largura_cm': dim?[1],
      'altura_cm': dim?[2],
    });
  }

  const utensilios = <(String, String, double, double, double, double)>[
    ('recipiente', 'Marmita de vidro', 18, 13, 6, 1050),
    ('recipiente', 'Pote pequeno', 11, 11, 5, 450),
    ('recipiente', 'Marmita com divisórias', 23, 17, 5, 1200),
    ('recipiente', 'Tigela', 15, 15, 7, 700),
    ('recipiente', 'Copo medidor', 8, 8, 12, 500),
    ('colher', 'Colher de sopa', 20, 4.5, 2.5, 15),
    ('colher', 'Colher de chá', 14, 3, 1.5, 5),
    ('colher', 'Colher de sobremesa', 17, 3.8, 2, 10),
    ('colher', 'Concha', 28, 9, 5, 90),
    ('colher', 'Colher medidora', 12, 4, 3, 30),
  ];
  for (final (tipo, nome, c, l, a, ml) in utensilios) {
    await db.insert('utensilio', {
      'usuario_id': usuario,
      'tipo': tipo,
      'nome': nome,
      'comprimento_cm': c,
      'largura_cm': l,
      'altura_cm': a,
      'capacidade_ml': ml,
    });
  }

  const refeicoes = <(String, int, List<String>)>[
    (
      'Café da manhã',
      25,
      ['Ovo cozido', 'Pão integral', 'Banana', 'Leite desnatado'],
    ),
    (
      'Almoço',
      35,
      [
        'Arroz cozido',
        'Feijão cozido',
        'Peito de frango',
        'Brócolis',
        'Azeite',
      ],
    ),
    ('Lanche', 10, ['Aveia', 'Banana', 'Leite desnatado']),
    ('Jantar', 30, ['Arroz cozido', 'Peito de frango', 'Brócolis', 'Azeite']),
  ];
  final idsRefeicoes = <int>[];
  for (final (i, (nome, pct, itens)) in refeicoes.indexed) {
    final id = await db.insert('refeicao', {
      'usuario_id': usuario,
      'nome': nome,
      'percentual_meta': pct,
      'ordem': i,
    });
    idsRefeicoes.add(id);
    for (final item in itens) {
      await db.insert('refeicao_alimento', {
        'refeicao_id': id,
        'alimento_id': ids[item],
      });
    }
  }

  final grupos = <String, int>{};
  for (final nome in [
    'Peito',
    'Costas',
    'Pernas',
    'Ombro',
    'Bíceps',
    'Tríceps',
    'Abdômen',
  ]) {
    grupos[nome] = await db.insert('grupo_muscular', {'nome': nome});
  }
  const maquinas = [
    ('Supino reto', 'Peito'),
    ('Peck deck', 'Peito'),
    ('Tríceps na polia', 'Tríceps'),
    ('Puxada na frente', 'Costas'),
    ('Remada baixa', 'Costas'),
    ('Rosca direta', 'Bíceps'),
    ('Leg press', 'Pernas'),
    ('Abdominal máquina', 'Abdômen'),
  ];
  for (final (nome, grupo) in maquinas) {
    await db.insert('maquina', {
      'usuario_id': usuario,
      'grupo_muscular_id': grupos[grupo],
      'nome': nome,
    });
  }

  // modelo configurado (ainda não aplicado)
  final plano = await db.insert('plano_treino', {
    'usuario_id': usuario,
    'modelo': 'ABC',
    'ativo': 0,
    'criado_em': agora.toIso8601String(),
  });
  const modelo = {
    'A': ['Peito', 'Ombro', 'Tríceps'],
    'B': ['Costas', 'Bíceps'],
    'C': ['Pernas', 'Abdômen'],
  };
  for (final (i, e) in modelo.entries.indexed) {
    final treino = await db.insert('treino', {
      'plano_treino_id': plano,
      'letra': e.key,
      'posicao_fila': i,
    });
    for (final g in e.value) {
      await db.insert('treino_grupo', {
        'treino_id': treino,
        'grupo_muscular_id': grupos[g],
      });
    }
  }

  const exercicios = [
    ('Supino reto', '3 x 12'),
    ('Peck deck', '3 x 12'),
    ('Tríceps na polia', '3 x 12'),
    ('Puxada na frente', '3 x 12'),
    ('Remada baixa', '3 x 12'),
    ('Rosca direta', '3 x 12'),
    ('Leg press', '4 x 12'),
    ('Abdominal máquina', '3 x 20'),
  ];
  final idsExercicios = <int>[];
  for (final (i, (nome, rep)) in exercicios.indexed) {
    idsExercicios.add(
      await db.insert('exercicio', {
        'usuario_id': usuario,
        'nome': nome,
        'repeticao': rep,
        'ordem': i,
      }),
    );
  }
  await dividirExercicios(db, usuario);

  // dias anteriores de exemplo, para os calendários não começarem vazios
  const refeicoesFeitas = [4, 4, 3, 4, 4, 4, 0, 4, 2, 4, 4, 4];
  const diasDeTreino = [1, 3, 4, 6, 8, 10];
  for (var atras = 1; atras <= refeicoesFeitas.length; atras++) {
    final data = DateTime(agora.year, agora.month, agora.day - atras, 12);
    final dia = await db.insert('dia', {
      'usuario_id': usuario,
      'data': chaveDia(data),
      'refeicoes_previstas': 4,
    });
    for (var i = 0; i < refeicoesFeitas[atras - 1]; i++) {
      await db.insert('registro_refeicao', {
        'dia_id': dia,
        'refeicao_id': idsRefeicoes[i],
        'nome_refeicao': refeicoes[i].$1,
        'origem': 'planejada',
        'kcal': 0,
        'proteina_g': 0,
        'carbo_g': 0,
        'gordura_g': 0,
        'concluida_em': data.toIso8601String(),
      });
    }
    if (diasDeTreino.contains(atras)) {
      await db.insert('exercicio_concluido', {
        'dia_id': dia,
        'exercicio_id': idsExercicios.first,
        'concluido_em': data.toIso8601String(),
      });
    }
  }

  await db.insert('mensagem_chat', {
    'usuario_id': usuario,
    'autor': 'assistente',
    'tipo': 'texto',
    'conteudo': Prompts.saudacao,
    'criado_em': agora.toIso8601String(),
  });
}
