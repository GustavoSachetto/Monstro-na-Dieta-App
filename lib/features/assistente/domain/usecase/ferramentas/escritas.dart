import '../../../../../core/consts/app_consts.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/utils/datas.dart';
import '../../../../../core/utils/result.dart';
import '../../../../../core/utils/texto.dart';
import '../../../../alimentos/domain/entity/alimento.dart';
import '../../../../dieta/domain/entity/avaliacao.dart';
import '../../../../dieta/domain/entity/meta_dieta.dart';
import '../../../../dieta/domain/usecase/calcular_referencia.dart';
import '../../../../refeicoes/domain/entity/refeicao.dart';
import '../../../../../core/ui/l10n/formatadores.dart';
import '../../../../../core/ui/l10n/l10n.dart';
import '../ferramenta.dart';
import '../prompts.dart';
import 'fontes.dart';

final _refeicao = texto('Nome da refeição.');

String _rotuloDaUnidade(Unidade unidade) =>
    unidade == Unidade.unidade ? textos.unidadeUn : unidade.name;

String _rotuloDoObjetivo(Objetivo objetivo) => switch (objetivo) {
  Objetivo.massa => textos.objetivoMassa,
  Objetivo.gordura => textos.objetivoGordura,
  Objetivo.custom => textos.objetivoCustom,
};

String _resumoDaMeta(MetaDieta m) =>
    '${m.kcal.round()} kcal · '
    '${textos.resumoMacros(m.proteinaG.round(), m.carboG.round(), m.gorduraG.round())}';

/// Ferramentas de escrita. Cada uma valida os dados e descreve a mudança;
/// a validação roda de novo na hora de aplicar.
List<FerramentaEscrita> escritas(Fontes f) {
  Future<Refeicao> refeicaoDe(Argumentos args) async => acharPorNome<Refeicao>(
    (await f.refeicoes.listar()).unwrap,
    (r) => r.nome,
    args.textoDe('refeicao'),
    TipoDeItem.refeicao,
  );

  Future<Alimento> alimentoDe(Argumentos args, String chave) async =>
      acharPorNome<Alimento>(
        (await f.alimentos.listar()).unwrap.where((a) => a.ativo),
        (a) => a.nome,
        args.textoDe(chave),
        TipoDeItem.alimento,
      );

  bool tem(Refeicao r, Alimento a) =>
      r.alimentos.any((x) => x.alimentoId == a.id);

  /// Meta recalculada para o peso e o sexo atuais, valendo a partir de hoje.
  Future<MetaDieta> recalcular(MetaDieta meta, double pesoKg) async =>
      calcularReferencia(
        meta.copiar(vigenteDesde: chaveHoje()),
        sexo: (await f.dieta.obterUsuario()).unwrap.sexo,
        pesoKg: pesoKg,
      );

  Future<void> ok(Future<Result<Object?>> futuro) async =>
      (await futuro).unwrap;

  return [
    FerramentaEscrita(
      'registrar_treino_calorias',
      Prompts.registrarTreino,
      parametros: {'kcal': numeroDe('Calorias gastas, de 0 a 5000.')},
      obrigatorios: ['kcal'],
      preparar: (args) async {
        final kcal = args.numeroEntre('kcal', 0, 5000).round();
        return Mudanca(
          kcal == 0 ? textos.removerTreinoHoje : textos.registrarTreino,
          kcal == 0 ? textos.metaVoltaAoNormal : textos.kcalDivididas(kcal),
          () => ok(f.salvarTreinoDoDia(kcal)),
        );
      },
    ),
    FerramentaEscrita(
      'concluir_refeicao',
      Prompts.concluirRefeicao,
      parametros: {'refeicao': _refeicao},
      obrigatorios: ['refeicao'],
      preparar: (args) async {
        final r = await refeicaoDe(args);
        final p = (await f.painel()).unwrap;
        if (p.feitas.containsKey(r.id)) {
          throw ErroFerramenta(FailureCode.jaConcluida, [r.nome]);
        }
        final kcal = p.plano[r.id]!.fold(0.0, (t, i) => t + i.macros.kcal);
        return Mudanca(
          textos.concluirNome(r.nome),
          textos.kcalPlanejadas(kcal.round()),
          () => ok(f.concluirRefeicao(r.id!)),
        );
      },
    ),
    FerramentaEscrita(
      'desfazer_refeicao',
      Prompts.desfazerRefeicao,
      parametros: {'refeicao': _refeicao},
      obrigatorios: ['refeicao'],
      preparar: (args) async {
        final r = await refeicaoDe(args);
        final p = (await f.painel()).unwrap;
        if (!p.feitas.containsKey(r.id)) {
          throw ErroFerramenta(FailureCode.naoConcluida, [r.nome]);
        }
        return Mudanca(
          textos.desfazerNome(r.nome),
          textos.voltaPendente,
          () => ok(f.desfazerRefeicao(r.id!)),
        );
      },
    ),
    FerramentaEscrita(
      'criar_refeicao',
      Prompts.criarRefeicao,
      parametros: {
        'nome': texto('Nome da nova refeição.'),
        'percentual': numeroDe('Fatia da meta do dia, de 1 a 90.'),
        'alimentos': {
          'type': 'array',
          'description': 'Nomes de alimentos já cadastrados.',
          'items': {'type': 'string'},
        },
      },
      obrigatorios: ['nome', 'percentual'],
      preparar: (args) async {
        final nome = args.textoDe('nome');
        if (nome.length > 30) {
          throw const ErroFerramenta(FailureCode.nomeAte30);
        }
        final validacao = await f.validarNomeRefeicao(nome);
        if (validacao case Error(:final failure)) {
          throw ErroFerramenta(failure.code, failure.args);
        }
        final pct = args.numeroEntre('percentual', 1, 90).round();
        final ativos = (await f.alimentos.listar()).unwrap.where(
          (a) => a.ativo,
        );
        final escolhidos = [
          for (final n in args['alimentos'] as List? ?? const [])
            acharPorNome(ativos, (a) => a.nome, '$n', TipoDeItem.alimento),
        ];
        return Mudanca(
          textos.novaRefeicaoNome(nome),
          [
            textos.percentualDaMeta(pct),
            if (escolhidos.isNotEmpty) escolhidos.map((a) => a.nome).join(', '),
          ].join(' · '),
          () async {
            await ok(f.adicionarRefeicao(nome, pct));
            final criada = (await f.refeicoes.listar()).unwrap.firstWhere(
              (r) => r.nome == nome,
            );
            for (final a in escolhidos) {
              await ok(f.adicionarAlimentoNaRefeicao(criada.id!, a.id!));
            }
          },
        );
      },
    ),
    FerramentaEscrita(
      'excluir_refeicao',
      Prompts.excluirRefeicao,
      parametros: {'refeicao': _refeicao},
      obrigatorios: ['refeicao'],
      preparar: (args) async {
        final r = await refeicaoDe(args);
        if ((await f.refeicoes.listar()).unwrap.length <= 1) {
          throw const ErroFerramenta(FailureCode.unicaRefeicao);
        }
        return Mudanca(
          textos.excluirNome(r.nome),
          textos.outrasDividem,
          () => ok(f.excluirRefeicao(r.id!)),
        );
      },
    ),
    FerramentaEscrita(
      'adicionar_alimento_na_refeicao',
      Prompts.adicionarAlimentoNaRefeicao,
      parametros: {
        'refeicao': _refeicao,
        'alimento': texto('Nome do alimento.'),
      },
      obrigatorios: ['refeicao', 'alimento'],
      preparar: (args) async {
        final r = await refeicaoDe(args);
        final a = await alimentoDe(args, 'alimento');
        if (tem(r, a)) {
          throw ErroFerramenta(FailureCode.jaTem, [r.nome, a.nome]);
        }
        return Mudanca(
          textos.adicionarEm(r.nome),
          a.nome,
          () => ok(f.adicionarAlimentoNaRefeicao(r.id!, a.id!)),
        );
      },
    ),
    FerramentaEscrita(
      'remover_alimento_da_refeicao',
      Prompts.removerAlimentoDaRefeicao,
      parametros: {
        'refeicao': _refeicao,
        'alimento': texto('Nome do alimento.'),
      },
      obrigatorios: ['refeicao', 'alimento'],
      preparar: (args) async {
        final r = await refeicaoDe(args);
        final a = await alimentoDe(args, 'alimento');
        if (!tem(r, a)) {
          throw ErroFerramenta(FailureCode.naoTem, [r.nome, a.nome]);
        }
        return Mudanca(
          textos.removerDe(r.nome),
          a.nome,
          () => ok(f.removerAlimentoDaRefeicao(r.id!, a.id!)),
        );
      },
    ),
    FerramentaEscrita(
      'trocar_alimento',
      Prompts.trocarAlimento,
      parametros: {
        'refeicao': _refeicao,
        'remover': texto('Alimento que sai.'),
        'adicionar': texto('Alimento que entra.'),
      },
      obrigatorios: ['refeicao', 'remover', 'adicionar'],
      preparar: (args) async {
        final r = await refeicaoDe(args);
        final sai = await alimentoDe(args, 'remover');
        final entra = await alimentoDe(args, 'adicionar');
        if (!tem(r, sai)) {
          throw ErroFerramenta(FailureCode.naoTem, [r.nome, sai.nome]);
        }
        if (tem(r, entra)) {
          throw ErroFerramenta(FailureCode.jaTem, [r.nome, entra.nome]);
        }
        return Mudanca(
          textos.trocarAlimentoEm(r.nome),
          '${sai.nome} → ${entra.nome}',
          () async {
            await ok(f.adicionarAlimentoNaRefeicao(r.id!, entra.id!));
            await ok(f.removerAlimentoDaRefeicao(r.id!, sai.id!));
          },
        );
      },
    ),
    FerramentaEscrita(
      'cadastrar_alimento',
      Prompts.cadastrarAlimento,
      parametros: {
        'nome': texto('Nome do alimento.'),
        'quantidade_referencia': numeroDe(
          'Quantidade a que os valores se referem.',
        ),
        'unidade': texto('Unidade.', opcoes: ['g', 'ml', 'unidade']),
        'kcal': numeroDe('Calorias.'),
        'proteina_g': numeroDe('Proteína em gramas.'),
        'carbo_g': numeroDe('Carboidrato em gramas.'),
        'gordura_g': numeroDe('Gordura em gramas.'),
      },
      obrigatorios: [
        'nome', 'quantidade_referencia', 'unidade', //
        'kcal', 'proteina_g', 'carbo_g', 'gordura_g',
      ],
      preparar: (args) async {
        final nome = args.textoDe('nome');
        final existe = (await f.alimentos.listar()).unwrap.any(
          (a) => a.ativo && semAcento(a.nome) == semAcento(nome),
        );
        if (existe) throw ErroFerramenta(FailureCode.jaCadastrado, [nome]);
        final unidade = Unidade.values.asNameMap()[args.textoDe('unidade')];
        if (unidade == null) {
          throw const ErroFerramenta(FailureCode.unidadeInvalida);
        }
        final qtd = args.numeroEntre('quantidade_referencia', 0.1, 5000);
        final kcal = args.numeroEntre('kcal', 0, 5000);
        final p = args.numeroEntre('proteina_g', 0, 1000);
        final c = args.numeroEntre('carbo_g', 0, 1000);
        final g = args.numeroEntre('gordura_g', 0, 1000);
        return Mudanca(
          textos.cadastrarNome(nome),
          '${numero(qtd)} ${_rotuloDaUnidade(unidade)}: ${numero(kcal)} kcal · '
          '${textos.seloProteina} ${numero(p)} · ${textos.seloCarbo} ${numero(c)} · '
          '${textos.seloGordura} ${numero(g)}',
          () => ok(
            f.alimentos.salvar(
              Alimento(
                usuarioId: usuarioLocal,
                nome: nome,
                qtdReferencia: qtd,
                unidade: unidade,
                kcal: kcal,
                proteina: p,
                carbo: c,
                gordura: g,
              ),
            ),
          ),
        );
      },
    ),
    FerramentaEscrita(
      'atualizar_meta',
      Prompts.atualizarMeta,
      parametros: {
        'objetivo': texto(
          'Objetivo.',
          opcoes: [for (final o in Objetivo.values) o.name],
        ),
        'biotipo': texto(
          'Biotipo.',
          opcoes: [for (final b in Biotipo.values) b.name],
        ),
        'proteina_g_kg': numeroDe('Gramas de proteína por kg.'),
        'carbo_g_kg': numeroDe('Gramas de carboidrato por kg.'),
        'gordura_g_kg': numeroDe('Gramas de gordura por kg.'),
      },
      preparar: (args) async {
        final objetivo = Objetivo.values
            .asNameMap()[args.textoOpcional('objetivo')];
        final biotipo = Biotipo.values
            .asNameMap()[args.textoOpcional('biotipo')];
        double? faixa(String chave, num minimo, num maximo) =>
            args[chave] == null
            ? null
            : args.numeroEntre(chave, minimo, maximo);
        final p = faixa('proteina_g_kg', 0.8, 3.5);
        final c = faixa('carbo_g_kg', 0.5, 10);
        final g = faixa('gordura_g_kg', 0.5, 2.5);
        if ([objetivo, biotipo, p, c, g].every((v) => v == null)) {
          throw const ErroFerramenta(FailureCode.digaOQueMudar);
        }
        final atual = (await f.dieta.metaAtual()).unwrap;
        final manual = p != null || c != null || g != null;
        final nova = await recalcular(
          atual.copiar(
            objetivo: manual ? Objetivo.custom : objetivo,
            biotipo: biotipo,
            proteinaGKg: p,
            carboGKg: c,
            gorduraGKg: g,
          ),
          (await f.dieta.ultimaAvaliacao()).unwrap.pesoKg,
        );
        return Mudanca(
          textos.atualizarReferencia,
          '${_rotuloDoObjetivo(nova.objetivo)}: ${_resumoDaMeta(nova)}',
          () => ok(f.dieta.salvarMeta(nova)),
        );
      },
    ),
    FerramentaEscrita(
      'atualizar_peso',
      Prompts.atualizarPeso,
      parametros: {'peso_kg': numeroDe('Peso atual em kg.')},
      obrigatorios: ['peso_kg'],
      preparar: (args) async {
        final peso = args.numeroEntre('peso_kg', 30, 300);
        final anterior = (await f.dieta.ultimaAvaliacao()).unwrap;
        final nova = await recalcular((await f.dieta.metaAtual()).unwrap, peso);
        return Mudanca(
          textos.registrarPeso,
          textos.pesoMeta(
            numero(anterior.pesoKg),
            numero(peso),
            _resumoDaMeta(nova),
          ),
          () async {
            await ok(
              f.dieta.salvarAvaliacao(
                Avaliacao(
                  usuarioId: anterior.usuarioId,
                  data: chaveHoje(),
                  alturaCm: anterior.alturaCm,
                  pesoKg: peso,
                ),
              ),
            );
            await ok(f.dieta.salvarMeta(nova));
          },
        );
      },
    ),
    FerramentaEscrita(
      'marcar_exercicio',
      Prompts.marcarExercicio,
      parametros: {
        'exercicio': texto('Nome do exercício.'),
        'concluido': logico('true marca, false desmarca.'),
      },
      obrigatorios: ['exercicio', 'concluido'],
      preparar: (args) async {
        final e = acharPorNome(
          (await f.treino.exercicios()).unwrap,
          (e) => e.nome,
          args.textoDe('exercicio'),
          TipoDeItem.exercicio,
        );
        final concluido = args['concluido'] != false;
        return Mudanca(
          concluido ? textos.concluirExercicio : textos.desmarcarExercicio,
          e.nome,
          () => ok(f.marcarExercicio(e.id!, concluido: concluido)),
        );
      },
    ),
    FerramentaEscrita(
      'adicionar_exercicio',
      Prompts.adicionarExercicio,
      parametros: {
        'exercicio': texto('Nome do exercício.'),
        'repeticao': texto('Séries x repetições, ex.: 3 x 12.'),
        'treino': texto('Letra do treino; vazio usa o próximo da fila.'),
      },
      obrigatorios: ['exercicio', 'repeticao'],
      preparar: (args) async {
        final nome = args.textoDe('exercicio');
        final rep = args.textoDe('repeticao');
        if (nome.length > 40 || rep.length > 20) {
          throw const ErroFerramenta(FailureCode.nomeOuRepeticaoLongos);
        }
        final letra = args.textoOpcional('treino')?.toUpperCase();
        final treinos =
            (await f.treino.plano(ativo: true)).unwrap?.treinos ?? [];
        if (letra != null && !treinos.any((t) => t.letra == letra)) {
          throw ErroFerramenta(FailureCode.treinoInexistente, [
            letra,
            treinos.map((t) => t.letra).join(', '),
          ]);
        }
        return Mudanca(
          textos.adicionarExercicio,
          [nome, rep, if (letra != null) textos.treinoLetra(letra)].join(' · '),
          () => ok(f.adicionarExercicio(nome, rep, letra: letra)),
        );
      },
    ),
    FerramentaEscrita(
      'remover_exercicio',
      Prompts.removerExercicio,
      parametros: {'exercicio': texto('Nome do exercício.')},
      obrigatorios: ['exercicio'],
      preparar: (args) async {
        final e = acharPorNome(
          (await f.treino.exercicios()).unwrap,
          (e) => e.nome,
          args.textoDe('exercicio'),
          TipoDeItem.exercicio,
        );
        return Mudanca(
          textos.removerExercicio,
          e.nome,
          () => ok(f.treino.excluirExercicio(e.id!)),
        );
      },
    ),
  ];
}
