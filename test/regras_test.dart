import 'package:monstro_na_dieta/features/alimentos/domain/entity/alimento.dart';
import 'package:monstro_na_dieta/features/treino/presentation/widget/demonstracoes.g.dart';
import 'package:monstro_na_dieta/features/treino/presentation/widget/demonstracoes_extras.dart';
import 'package:monstro_na_dieta/features/treino/presentation/widget/olhos.dart';
import 'package:monstro_na_dieta/core/ui/widgets/imagens.dart';
import 'package:monstro_na_dieta/features/treino/presentation/widget/demonstracao.dart';

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:monstro_na_dieta/core/ui/l10n/formatadores.dart';
import 'package:monstro_na_dieta/features/foto/domain/entity/foto.dart';
import 'package:monstro_na_dieta/core/consts/app_consts.dart';
import 'package:monstro_na_dieta/core/database/divisao_inicial.dart';
import 'package:monstro_na_dieta/core/utils/datas.dart';
import 'package:monstro_na_dieta/features/auth/domain/entity/sessao.dart';
import 'package:monstro_na_dieta/features/dieta/domain/entity/meta_dieta.dart';
import 'package:monstro_na_dieta/features/refeicoes/domain/usecase/medir_em_colheres.dart';
import 'package:monstro_na_dieta/features/refeicoes/presentation/bloc/prato_estimado.dart';
import 'package:monstro_na_dieta/features/refeicoes/domain/entity/registro_refeicao.dart';
import 'package:monstro_na_dieta/features/utensilios/domain/entity/utensilio.dart';
import 'package:sqflite_common/sqlite_api.dart';

import 'apoio.dart';

void main() {
  test('quantidade escolhida fica fixa e vale ao concluir', () async {
    final (db, app) = await abrirApp();
    final cafe = app.refeicoes.refeicoes.first;
    final antes = app.refeicoes.plano[cafe.id]!.first;
    final alimento = antes.alimentoId!;
    RegistroItem item() => app.refeicoes.plano[cafe.id]!.firstWhere(
      (i) => i.alimentoId == alimento,
    );

    await app.refeicoes.definirQuantidade(cafe.id!, alimento, 1);
    expect(item().quantidade, 1);
    // os macros acompanham a quantidade
    expect(
      item().macros.kcal,
      closeTo(antes.macros.kcal / antes.quantidade, 0.01),
    );

    await app.refeicoes.concluir(cafe);
    expect(
      app.refeicoes.feitas[cafe.id]!.itens
          .firstWhere((i) => i.alimentoId == alimento)
          .quantidade,
      1,
    );
    await app.refeicoes.desfazer(cafe);

    // no automático o app recalcula a porção
    await app.refeicoes.definirQuantidade(cafe.id!, alimento, null);
    expect(app.refeicoes.refeicoes.first.alimentos.first.quantidade, isNull);
    expect(item().quantidade, greaterThan(0));
    await db.close();
  });

  test('refeições mudam de posição e a ordem fica gravada', () async {
    final (db, app) = await abrirApp();
    List<String> nomes() => [for (final r in app.refeicoes.refeicoes) r.nome];
    final jantar = app.refeicoes.refeicoes.last;

    await app.refeicoes.mover(jantar, -1);
    expect(nomes(), ['Café da manhã', 'Almoço', 'Jantar', 'Lanche']);
    await app.refeicoes.mover(app.refeicoes.refeicoes.first, -1); // já no topo
    expect(nomes().first, 'Café da manhã');
    await app.refeicoes.mover(app.refeicoes.refeicoes.first, 1);
    await app.refeicoes.carregar();
    expect(nomes(), ['Almoço', 'Café da manhã', 'Jantar', 'Lanche']);
    await db.close();
  });

  test('todo exercício, máquina e alimento do seed tem desenho', () async {
    final (db, app) = await abrirApp();
    for (final e in app.treino.exercicios) {
      expect(temDemonstracao(e.nome), isTrue, reason: e.nome);
    }
    for (final m in app.treino.maquinas) {
      expect(
        imagensDe(m.fotos, m.nome, maquina: true),
        isNotEmpty,
        reason: m.nome,
      );
      expect(temDemonstracao(m.nome), isTrue, reason: m.nome);
    }
    for (final a in app.alimentos.ativos) {
      expect(imagensDe(a.fotos, a.nome), isNotEmpty, reason: a.nome);
    }
    await db.close();
  });

  test('toda animação tem cabeça e olhar definido', () {
    final todas = {...demonstracoes, ...demonstracoesExtras};
    expect(olhares.keys.toSet(), todas.keys.toSet());
    for (final MapEntry(key: nome, value: pecas) in todas.entries) {
      final cabecas = pecas.whereType<Bola>().where(
        (b) => b.cor == 0xFFE9B48C && b.raio >= 8,
      );
      expect(cabecas, hasLength(1), reason: nome);
    }
  });

  test('editar alimento e utensílio atualiza sem duplicar', () async {
    final (db, app) = await abrirApp();
    Alimento arroz() =>
        app.alimentos.ativos.firstWhere((a) => a.nome == 'Arroz Branco Cozido');
    final a = arroz();
    await app.alimentos.salvar(
      Alimento(
        id: a.id,
        usuarioId: a.usuarioId,
        nome: a.nome,
        qtdReferencia: a.qtdReferencia,
        unidade: Unidade.unidade,
        carbo: a.carbo,
        gordura: a.gordura,
        proteina: a.proteina,
        kcal: 999,
      ),
    );
    await app.refeicoes.carregar();
    expect(app.alimentos.ativos, hasLength(15));
    expect(arroz().kcal, 999);
    // a unidade mudou: a quantidade fixa em gramas é descartada
    final almoco = app.refeicoes.refeicoes[1];
    expect(
      almoco.alimentos.firstWhere((x) => x.alimentoId == a.id).quantidade,
      isNull,
    );

    final u = app.utensilios.todos.first;
    await app.utensilios.salvar(
      Utensilio(
        id: u.id,
        usuarioId: u.usuarioId,
        tipo: u.tipo,
        nome: 'Marmita nova',
        comprimento: u.comprimento,
        largura: u.largura,
        altura: u.altura,
        capacidadeMl: 900,
      ),
    );
    expect(app.utensilios.todos, hasLength(10));
    expect(app.utensilios.todos.first.nome, 'Marmita nova');
    await db.close();
  });

  test('separador de dias da conversa', () {
    final hoje = DateTime(2026, 3, 1, 8);
    expect(rotuloDoDia(DateTime(2026, 3, 1, 23, 59), hoje), 'Hoje');
    expect(rotuloDoDia(DateTime(2026, 2, 28), hoje), 'Ontem');
    expect(rotuloDoDia(DateTime(2026, 1, 5), hoje), '5 de janeiro');
    expect(rotuloDoDia(DateTime(2025, 12, 31), hoje), '31 de dezembro de 2025');
    expect(horaDe(DateTime(2026, 3, 1, 7, 5)), '07:05');
  });

  late Database db;
  late App app;

  setUp(() async => (db, app) = await abrirApp());
  tearDown(() => db.close());

  Map<String, double> porcoes(String refeicao) {
    final r = app.refeicoes.refeicoes.firstWhere((r) => r.nome == refeicao);
    return {
      for (final i in app.refeicoes.plano[r.id]!) i.descricao: i.quantidade,
    };
  }

  int somaPct() =>
      app.refeicoes.refeicoes.fold(0, (t, r) => t + r.percentualMeta);

  test('o banco nasce com os dados de exemplo', () {
    expect(app.alimentos.ativos, hasLength(15));
    expect(app.utensilios.doTipo(TipoUtensilio.colher), hasLength(5));
    expect(app.refeicoes.refeicoes, hasLength(4));
    expect(app.treino.maquinas, hasLength(11));
    expect(
      app.treino.exercicios.where((e) => e.maquinaId != null),
      hasLength(13),
    );
    expect(app.treino.exercicios, hasLength(21));
    expect(app.treino.exercicios.map((e) => e.repeticao).toSet(), {'4 x 12'});
    expect(app.treino.fila, ['A', 'B', 'C']);
    expect(app.treino.visiveis, hasLength(7));
    expect(app.assistente.mensagens, hasLength(1));
  });

  test('um banco sem divisão ganha A, B e C sem perder exercícios', () async {
    await db.update('exercicio', {'treino_id': null});
    await db.delete('plano_treino', where: 'ativo = 1');
    await app.treino.carregar();
    expect(app.treino.fila, isEmpty);

    await dividirExercicios(db, usuarioLocal);
    await app.treino.carregar();
    expect(app.treino.fila, ['A', 'B', 'C']);
    expect(app.treino.exercicios, hasLength(21));
    app.treino.selecionar('C');
    expect(app.treino.visiveis.map((e) => e.nome), contains('Leg press 45°'));
  });

  test('login simulado guarda a sessão sem guardar a senha', () async {
    expect(app.auth.logado, isFalse);
    await app.auth.entrar(' eu@exemplo.com ', 'segredo');
    await app.auth.carregar();
    expect(app.auth.sessao?.email, 'eu@exemplo.com');
    expect((await db.query('sessao')).first.values, isNot(contains('segredo')));
    await app.auth.sair();
    expect(app.auth.logado, isFalse);
    await app.auth.entrarComGoogle();
    expect(app.auth.sessao?.provedor, Provedor.google);
  });

  test('o seed traz a dieta com as quantidades definidas', () {
    expect(porcoes('Café da manhã'), {
      'Pão Francês': 2,
      'Ovo Inteiro': 3,
      'Leite Integral': 200,
      'Banana': 1,
    });
    expect(porcoes('Lanche')['Leite Integral'], 300);
    expect(porcoes('Jantar').keys, hasLength(5));
    expect(app.dieta.meta.kcal, 2542);
    expect(somaPct(), 100);
  });

  test('concluir refeições cumpre o dia e rende XP; mudar o alimento não muda o passado', () async {
    final xpAntes = app.refeicoes.xpTotal;
    for (final r in app.refeicoes.refeicoes) {
      await app.refeicoes.concluir(r);
    }
    expect(
      app.refeicoes.resumos.firstWhere((d) => d.data == chaveHoje()).cumprido,
      isTrue,
    );
    expect(app.refeicoes.xpTotal, xpAntes + 40);
    final consumido = app.refeicoes.consumido.kcal;
    expect(consumido, greaterThan(2000));

    await app.alimentos.excluir(app.alimentos.ativos.first.id!);
    await app.refeicoes.carregar();
    expect(app.refeicoes.consumido.kcal, consumido);

    await app.refeicoes.desfazer(app.refeicoes.refeicoes.first);
    expect(app.refeicoes.consumido.kcal, lessThan(consumido));
  });

  test('percentuais somam 100 ao adicionar e remover refeições', () async {
    expect(await app.refeicoes.adicionar('almoço', 10), isNotNull);
    expect(await app.refeicoes.adicionar('Ceia', 10), isNull);
    expect(somaPct(), 100);
    await app.refeicoes.excluir(app.refeicoes.refeicoes.first);
    expect(app.refeicoes.refeicoes, hasLength(4));
    expect(somaPct(), 100);
  });

  test('treino repõe calorias só nas refeições pendentes', () async {
    final primeira = app.refeicoes.refeicoes.first;
    await app.refeicoes.concluir(primeira);
    await app.refeicoes.salvarTreino(600);
    expect(app.refeicoes.metaDoDia.kcal, 3142);
    expect(app.refeicoes.extras[primeira.id], 0);
    expect(
      app.refeicoes.extras.values.fold(0.0, (t, v) => t + v),
      closeTo(600, .01),
    );
  });

  test('referência diária por peso, sexo e biotipo', () async {
    await app.dieta.atualizarAvaliacao(pesoKg: 62);
    await app.dieta.atualizarMeta(biotipo: Biotipo.meso);
    expect(app.dieta.meta.kcal, 2294);
    await app.dieta.atualizarMeta(biotipo: Biotipo.ecto);
    expect(app.dieta.meta.kcal, 2542);
    await app.dieta.atualizarUsuario(sexo: 'F');
    expect(app.dieta.meta.carboG, 310);
    await app.dieta.atualizarMeta(proteinaGKg: 2.5);
    expect(app.dieta.meta.objetivo, Objetivo.custom);
    // gravou de verdade
    await app.dieta.carregar();
    expect(app.dieta.meta.proteinaGKg, 2.5);
    expect(app.dieta.avaliacao.pesoKg, 62);
  });

  test(
    'comi fora: o peso informado manda no total e o registro guarda a foto',
    () async {
      final prato = PratoEstimado.exemplo();
      expect(prato.total.kcal.round(), 1672);
      prato.informarPeso(500);
      expect(prato.pesoTotal, 500);
      prato.ajustar(prato.itens.first, 10);
      expect(prato.pesoTotal, 500);

      final r = app.refeicoes.refeicoes.first;
      await app.refeicoes.substituir(r, prato, Uint8List.fromList([1, 2, 3]));
      final registro = app.refeicoes.feitas[r.id]!;
      expect(registro.origem, Origem.fora);
      expect(registro.pesoTotalPratoG, 500);
      expect(registro.foto?.dados, [1, 2, 3]);
      expect(registro.foto?.finalidade, FinalidadeFoto.prato);
    },
  );

  test('colheres', () {
    final arroz = app.alimentos.ativos.firstWhere(
      (a) => a.nome == 'Arroz Branco Cozido',
    );
    final sopa = app.utensilios.todos.firstWhere(
      (u) => u.nome == 'Colher de sopa',
    );
    expect(emColheres(arroz, 175, sopa), '14');
  });

  test('separa o treino pelas máquinas e roda a fila', () async {
    await app.treino.escolherModelo('ABC');
    await app.treino.separar();
    expect(app.treino.fila, ['A', 'B', 'C']);
    expect(app.treino.visiveis.map((e) => e.nome), [
      'Peck deck',
      'Tríceps na polia',
    ]);
    for (final e in app.treino.visiveis) {
      await app.treino.marcar(e);
    }
    expect(app.treino.fila, ['B', 'C', 'A']);
    expect(app.treino.selecionada, 'B');
    expect(app.treino.diasComTreino, contains(chaveHoje()));
    // separar de novo não quebra o histórico
    await app.treino.escolherModelo('ABCD');
    await app.treino.moverGrupo('Abdômen', 'A');
    expect(app.treino.modelo['A'], contains('Abdômen'));
    await app.treino.separar();
    expect(app.treino.fila.first, 'A');
    expect(app.treino.modelo.keys.join(), 'ABCD');
  });
}
