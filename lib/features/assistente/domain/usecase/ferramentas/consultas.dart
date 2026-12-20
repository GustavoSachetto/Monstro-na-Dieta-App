import '../../../../../core/error/failures.dart';
import '../../../../../core/utils/datas.dart';
import '../../../../../core/utils/texto.dart';
import '../../../../refeicoes/domain/entity/macros.dart';
import '../../../../refeicoes/domain/usecase/medir_em_colheres.dart';
import '../../../../utensilios/domain/entity/utensilio.dart';
import '../ferramenta.dart';
import '../prompts.dart';
import 'fontes.dart';
import '../../../../../core/utils/result.dart';

Map<String, Object> _macros(Macros m) => {
  'kcal': m.kcal.round(),
  'proteina_g': m.proteina.round(),
  'carbo_g': m.carbo.round(),
  'gordura_g': m.gordura.round(),
};

/// Ferramentas de leitura. Não enviam nome, e-mail nem fotos ao modelo.
List<FerramentaConsulta> consultas(Fontes f) => [
  FerramentaConsulta(
    'consultar_perfil',
    Prompts.consultarPerfil,
    consultar: (_) async {
      final u = (await f.dieta.obterUsuario()).unwrap;
      final a = (await f.dieta.ultimaAvaliacao()).unwrap;
      final m = (await f.dieta.metaAtual()).unwrap;
      return {
        'sexo': u.sexo == 'F' ? 'feminino' : 'masculino',
        'idade': idadeEm(u.dataNascimento),
        'altura_cm': a.alturaCm,
        'peso_kg': a.pesoKg,
        'data_avaliacao': a.data,
        'peso_objetivo_kg': m.pesoObjetivoKg,
        'objetivo': m.objetivo.name,
        'biotipo': m.biotipo.name,
        'referencia_diaria': {
          'kcal': m.kcal,
          'proteina_g': m.proteinaG,
          'carbo_g': m.carboG,
          'gordura_g': m.gorduraG,
          'proteina_g_kg': m.proteinaGKg,
          'carbo_g_kg': m.carboGKg,
          'gordura_g_kg': m.gorduraGKg,
        },
      };
    },
  ),
  FerramentaConsulta(
    'consultar_dia',
    Prompts.consultarDia,
    consultar: (_) async {
      final p = (await f.painel()).unwrap;
      final meta = p.metaDoDia;
      final comido = p.consumido;
      return {
        'meta_do_dia': _macros(meta),
        'consumido': _macros(comido),
        'falta': _macros(meta + comido * -1),
        'kcal_de_treino_a_repor': p.kcalTreino,
        'refeicoes': [
          for (final r in p.refeicoes)
            {
              'nome': r.nome,
              'percentual_da_meta': r.percentualMeta,
              'concluida': p.feitas.containsKey(r.id),
              'comida_fora': p.feitas[r.id]?.origem.name == 'fora',
              'itens': [
                for (final i in p.feitas[r.id]?.itens ?? p.plano[r.id]!)
                  {
                    'alimento': i.descricao,
                    'quantidade': i.quantidade,
                    'unidade': i.unidade,
                    ..._macros(i.macros),
                  },
              ],
            },
        ],
      };
    },
  ),
  FerramentaConsulta(
    'consultar_alimentos',
    Prompts.consultarAlimentos,
    parametros: {'busca': texto('Parte do nome; vazio traz todos.')},
    consultar: (args) async {
      final termo = semAcento(args.textoOpcional('busca') ?? '');
      return {
        'alimentos': [
          for (final a in (await f.alimentos.listar()).unwrap)
            if (a.ativo && semAcento(a.nome).contains(termo))
              {
                'nome': a.nome,
                'quantidade_referencia': a.qtdReferencia,
                'unidade': a.unidade.name,
                'kcal': a.kcal,
                'proteina_g': a.proteina,
                'carbo_g': a.carbo,
                'gordura_g': a.gordura,
                'tem_volume_medido': a.volumeReferencia > 0,
              },
        ],
      };
    },
  ),
  FerramentaConsulta(
    'consultar_utensilios',
    Prompts.consultarUtensilios,
    consultar: (_) async => {
      'utensilios': [
        for (final u in (await f.utensilios.listar()).unwrap)
          {
            'nome': u.nome,
            'tipo': u.tipo.name,
            'capacidade_ml': u.capacidadeMl,
          },
      ],
    },
  ),
  FerramentaConsulta(
    'medir_em_colheres',
    Prompts.medirEmColheres,
    parametros: {
      'alimento': texto('Nome do alimento.'),
      'quantidade': numeroDe('Na unidade do alimento (g, ml ou unidades).'),
      'refeicao': texto('Para usar a porção planejada dessa refeição.'),
    },
    obrigatorios: ['alimento'],
    consultar: (args) async {
      final p = (await f.painel()).unwrap;
      final alimento = acharPorNome(
        p.alimentos.where((a) => a.ativo),
        (a) => a.nome,
        args.textoDe('alimento'),
        TipoDeItem.alimento,
      );
      if (alimento.mlPorUnidade <= 0) {
        throw ErroFerramenta(FailureCode.alimentoSemVolume, [alimento.nome]);
      }
      final colheres = colheresPorTamanho((await f.utensilios.listar()).unwrap);
      if (colheres.isEmpty) {
        throw const ErroFerramenta(FailureCode.semColheres);
      }
      var quantidade = args.numeroOpcional('quantidade');
      var origem = 'informada';
      if (quantidade == null) {
        final nome = args.textoOpcional('refeicao');
        final alvo = nome == null
            ? null
            : acharPorNome(
                p.refeicoes,
                (r) => r.nome,
                nome,
                TipoDeItem.refeicao,
              );
        for (final r in alvo == null ? p.refeicoes : [alvo]) {
          final item = p.plano[r.id]!
              .where((i) => i.alimentoId == alimento.id)
              .firstOrNull;
          if (item != null) {
            quantidade = item.quantidade;
            origem = 'porção de ${r.nome}';
            break;
          }
        }
        if (quantidade == null) {
          quantidade = alimento.qtdReferencia;
          origem = 'quantidade de referência';
        }
      }
      return {
        'alimento': alimento.nome,
        'quantidade': quantidade,
        'unidade': alimento.unidade.name,
        'origem_da_quantidade': origem,
        'colheres_rasas_aproximadas': {
          for (final Utensilio c in colheres)
            c.nome: emColheres(alimento, quantidade, c),
        },
      };
    },
  ),
  FerramentaConsulta(
    'consultar_treino',
    Prompts.consultarTreino,
    consultar: (_) async {
      final exercicios = (await f.treino.exercicios()).unwrap;
      final plano = (await f.treino.plano(ativo: true)).unwrap;
      final feitos = (await f.listarFeitosHoje()).unwrap;
      Map<String, Object> um(e) => {
        'nome': e.nome,
        'repeticao': e.repeticao,
        'feito_hoje': feitos.contains(e.id),
      };
      return {
        'fila': [
          for (final t in plano?.treinos ?? const [])
            {
              'treino': t.letra,
              'grupos': [for (final g in t.grupos) g.nome],
              'exercicios': [
                for (final e in exercicios.where((e) => e.treinoId == t.id))
                  um(e),
              ],
            },
        ],
        'sem_treino_definido': [
          for (final e in exercicios.where((e) => e.treinoId == null)) um(e),
        ],
        'maquinas': [
          for (final m in (await f.treino.maquinas()).unwrap)
            {'nome': m.nome, 'grupo': m.grupo.nome},
        ],
      };
    },
  ),
  FerramentaConsulta(
    'consultar_historico',
    Prompts.consultarHistorico,
    parametros: {'dias': numeroDe('Quantos dias (1 a 60). Padrão 14.')},
    consultar: (args) async {
      final quantos = (args.numeroOpcional('dias') ?? 14).round().clamp(1, 60);
      final agora = DateTime.now();
      final desde = chaveDia(
        DateTime(agora.year, agora.month, agora.day - quantos + 1, 12),
      );
      final comTreino = (await f.treino.diasComTreino()).unwrap;
      return {
        'dias': [
          for (final d in (await f.refeicoes.resumoDosDias()).unwrap)
            if (d.data.compareTo(desde) >= 0)
              {
                'data': d.data,
                'refeicoes_concluidas': d.concluidas,
                'refeicoes_previstas': d.previstas,
                'kcal_de_treino': d.kcalTreino,
                'treinou': comTreino.contains(d.data),
              },
        ],
      };
    },
  ),
];
