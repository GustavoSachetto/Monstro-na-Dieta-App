import 'package:sqflite_common/sqlite_api.dart';

import '../../features/assistente/domain/prompts.dart';
import '../utils/datas.dart';

/// Dados iniciais, gravados só quando o banco é criado.
Future<void> semear(DatabaseExecutor db) async {
  final agora = DateTime.now();
  final hoje = chaveDia(agora);

  final usuario = await db.insert('usuario', {
    'nome': 'Gustavo Sachetto da Cruz',
    'sexo': 'M',
    'data_nascimento': chaveDia(
      DateTime(agora.year - 20, agora.month, agora.day),
    ),
    'criado_em': agora.toIso8601String(),
  });
  await db.insert('avaliacao', {
    'usuario_id': usuario,
    'data': '2026-11-27',
    'altura_cm': 173,
    'peso_kg': 62,
  });
  await db.insert('meta_dieta', {
    'usuario_id': usuario,
    'vigente_desde': hoje,
    'objetivo': 'massa',
    'biotipo': 'ecto',
    'peso_objetivo_kg': 65,
    'proteina_g_kg': 2,
    'carbo_g_kg': 6,
    'gordura_g_kg': 1,
    'proteina_g': 124,
    'carbo_g': 372,
    'gordura_g': 62,
    'kcal': 2542,
  });

  // nome, porção de referência, unidade, carbo, gordura, proteína, kcal,
  // [comprimento, largura, altura] da porção, para a conta em colheres
  const alimentos =
      <(String, double, String, double, double, double, double, List<double>?)>[
        ('Pão Francês', 2, 'unidade', 58, 3, 9, 298, null),
        ('Ovo Inteiro', 3, 'unidade', 1.5, 15, 18, 215, null),
        ('Leite Integral', 200, 'ml', 10, 6, 6, 118, [6, 6, 5.6]),
        ('Banana', 1, 'unidade', 23, 0.3, 1, 90, null),
        ('Arroz Branco Cozido', 250, 'g', 70, 0.5, 6, 320, [8, 6, 6.25]),
        ('Feijão Carioca', 100, 'g', 14, 1, 5, 76, [7, 6, 2.5]),
        ('Filé de Frango Grelhado', 120, 'g', 0, 3, 38, 190, [10, 7, 1.8]),
        ('Azeite de Oliva', 13, 'ml', 0, 12, 0, 108, [3, 3, 1.45]),
        ('Aveia em flocos', 40, 'g', 23, 3, 6, 140, [6, 6, 2.67]),
        ('Pasta de Amendoim', 30, 'g', 5, 14, 8, 178, null),
        ('Macarrão Cozido', 250, 'g', 75, 1.5, 9, 350, null),
        ('Patinho Moído', 100, 'g', 0, 4.5, 22, 133, null),
        ('Molho de Tomate', 30, 'g', 3, 0, 0.5, 15, null),
        ('Whey protein', 30, 'g', 15, 0, 10, 118, null),
        ('Pão de forma', 50, 'g', 36, 5, 15, 124, null),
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

  // percentual da meta e, por alimento, a quantidade que o usuário come
  const refeicoes = <(String, int, Map<String, double>)>[
    (
      'Café da manhã',
      26,
      {'Pão Francês': 2, 'Ovo Inteiro': 3, 'Leite Integral': 200, 'Banana': 1},
    ),
    (
      'Almoço',
      25,
      {
        'Arroz Branco Cozido': 250,
        'Feijão Carioca': 100,
        'Filé de Frango Grelhado': 120,
        'Azeite de Oliva': 13,
      },
    ),
    (
      'Lanche',
      22,
      {
        'Leite Integral': 300,
        'Banana': 1,
        'Aveia em flocos': 40,
        'Pasta de Amendoim': 30,
      },
    ),
    (
      'Jantar',
      27,
      {
        'Macarrão Cozido': 250,
        'Patinho Moído': 100,
        'Molho de Tomate': 30,
        'Whey protein': 30,
        'Pão de forma': 50,
      },
    ),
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
    for (final MapEntry(key: item, value: qtd) in itens.entries) {
      await db.insert('refeicao_alimento', {
        'refeicao_id': id,
        'alimento_id': ids[item],
        'quantidade': qtd,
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
  // máquina, grupo e os exercícios do treino feitos nela
  const maquinas = [
    ('Peck deck', 'Peito', ['Peck deck (crucifixo)']),
    (
      'Tríceps na polia',
      'Tríceps',
      ['Tríceps corda', 'Tríceps pulley barra (pronada)'],
    ),
    (
      'Puxador frente',
      'Costas',
      ['Puxador frente aberto', 'Puxador frente fechado'],
    ),
    ('Remada baixa', 'Costas', ['Remada baixa com triângulo']),
    ('Leg press 45°', 'Pernas', ['Leg press 45°']),
    ('Cadeira extensora', 'Pernas', ['Cadeira extensora']),
    ('Cadeira adutora', 'Pernas', ['Cadeira adutora (fechar)']),
    ('Cadeira abdutora', 'Pernas', ['Cadeira abdutora (abrir)']),
    ('Cadeira flexora', 'Pernas', ['Cadeira flexora']),
    ('Mesa flexora', 'Pernas', ['Mesa flexora']),
    ('Panturrilha sentada', 'Pernas', ['Panturrilha sentada (máquina)']),
  ];
  final maquinaDe = <String, int>{};
  for (final (nome, grupo, feitos) in maquinas) {
    final id = await db.insert('maquina', {
      'usuario_id': usuario,
      'grupo_muscular_id': grupos[grupo],
      'nome': nome,
    });
    for (final exercicio in feitos) {
      maquinaDe[exercicio] = id;
    }
  }

  const modelo = {
    'A': ['Peito', 'Ombro', 'Tríceps', 'Abdômen'],
    'B': ['Pernas'],
    'C': ['Costas', 'Bíceps'],
  };
  const exercicios = {
    'A': [
      'Supino inclinado com halteres',
      'Peck deck (crucifixo)',
      'Tríceps corda',
      'Tríceps pulley barra (pronada)',
      'Elevação lateral halteres',
      'Elevação frontal com halter alternada',
      'Abdominal remador (militar)',
    ],
    'B': [
      'Leg press 45°',
      'Cadeira extensora',
      'Cadeira adutora (fechar)',
      'Cadeira abdutora (abrir)',
      'Cadeira flexora',
      'Mesa flexora',
      'Panturrilha sentada (máquina)',
    ],
    'C': [
      'Puxador frente aberto',
      'Puxador frente fechado',
      'Remada baixa com triângulo',
      'Rosca alternada',
      'Rosca direta com halteres',
      'Rosca concentrada',
      'Prancha',
    ],
  };

  // o treino em uso (ativo) e o mesmo modelo para ajustar depois
  final idsExercicios = <int>[];
  for (final ativo in [1, 0]) {
    final plano = await db.insert('plano_treino', {
      'usuario_id': usuario,
      'modelo': modelo.keys.join(),
      'ativo': ativo,
      'criado_em': agora.toIso8601String(),
    });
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
      if (ativo == 0) continue;
      for (final nome in exercicios[e.key]!) {
        idsExercicios.add(
          await db.insert('exercicio', {
            'usuario_id': usuario,
            'treino_id': treino,
            'maquina_id': maquinaDe[nome],
            'nome': nome,
            'repeticao': '4 x 12',
            'ordem': idsExercicios.length,
          }),
        );
      }
    }
  }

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
    'conteudo': Prompts.saudacaoGravada,
    'criado_em': agora.toIso8601String(),
  });
}
