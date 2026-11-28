import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:monstro_na_dieta/core/di/injector.dart';
import 'package:monstro_na_dieta/core/domain/foto.dart';
import 'package:monstro_na_dieta/core/domain/usuario_local.dart';
import 'package:monstro_na_dieta/core/storage/divisao_inicial.dart';
import 'package:monstro_na_dieta/core/utils/datas.dart';
import 'package:monstro_na_dieta/features/auth/domain/sessao.dart';
import 'package:monstro_na_dieta/features/dieta/domain/meta_dieta.dart';
import 'package:monstro_na_dieta/features/refeicoes/domain/medir_em_colheres.dart';
import 'package:monstro_na_dieta/features/refeicoes/domain/prato_estimado.dart';
import 'package:monstro_na_dieta/features/refeicoes/domain/registro_refeicao.dart';
import 'package:monstro_na_dieta/features/utensilios/domain/utensilio.dart';
import 'package:sqflite_common/sqlite_api.dart';

import 'apoio.dart';

void main() {
  test('separador de dias da conversa', () {
    final hoje = DateTime(2026, 3, 1, 8);
    expect(rotuloDoDia(DateTime(2026, 3, 1, 23, 59), hoje), 'Hoje');
    expect(rotuloDoDia(DateTime(2026, 2, 28), hoje), 'Ontem');
    expect(rotuloDoDia(DateTime(2026, 1, 5), hoje), '5 de janeiro');
    expect(rotuloDoDia(DateTime(2025, 12, 31), hoje), '31 de dezembro de 2025');
    expect(horaDe(DateTime(2026, 3, 1, 7, 5)), '07:05');
  });

  late Database db;
  late Injector app;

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
    expect(app.alimentos.ativos, hasLength(14));
    expect(app.utensilios.doTipo(TipoUtensilio.colher), hasLength(5));
    expect(app.refeicoes.refeicoes, hasLength(4));
    expect(app.treino.maquinas, hasLength(8));
    expect(app.treino.exercicios, hasLength(8));
    expect(app.treino.fila, ['A', 'B', 'C']);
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
    expect(app.treino.exercicios, hasLength(8));
    app.treino.selecionar('C');
    expect(app.treino.visiveis.map((e) => e.nome), [
      'Leg press',
      'Abdominal máquina',
    ]);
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

  test('porções iguais às da POC', () {
    expect(porcoes('Café da manhã'), {
      'Ovo cozido': 3,
      'Pão integral': 1,
      'Banana': 1,
      'Leite desnatado': 540,
    });
    expect(porcoes('Almoço'), {
      'Arroz cozido': 175, 'Feijão cozido': 145, 'Peito de frango': 125, //
      'Brócolis': 105, 'Azeite': 15,
    });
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
    expect(app.refeicoes.metaDoDia.kcal, 2620);
    expect(app.refeicoes.extras[primeira.id], 0);
    expect(
      app.refeicoes.extras.values.fold(0.0, (t, v) => t + v),
      closeTo(600, .01),
    );
  });

  test('referência diária por peso, sexo e biotipo', () async {
    await app.dieta.atualizarAvaliacao(pesoKg: 62);
    await app.dieta.atualizarMeta(objetivo: Objetivo.massa);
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
      (a) => a.nome == 'Arroz cozido',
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
      'Supino reto',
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
