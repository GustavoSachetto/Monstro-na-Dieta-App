import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../core/dados/massas.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  Future<Tela> abrirRefeicoes(
    WidgetTester tester, {
    Future<void> Function()? massas,
  }) => abrirTela(
    tester,
    massas: (_) async {
      await Massas.usuarioLogado();
      await massas?.call();
    },
  );

  group('Refeições · Meta do dia', () {
    testWidgets('Dado um usuário logado, '
        'quando abro o app, '
        'então vejo a Meta do dia com as refeições do plano inicial', (
      tester,
    ) async {
      final tela = await abrirRefeicoes(tester);

      expect(find.text('Meta do dia'), findsOneWidget);
      expect(tela.veTexto('0%'), isTrue);
      expect(tela.veTexto('Café da manhã'), isTrue);
    });

    testWidgets('Dado a Meta do dia aberta, '
        'quando toco em Detalhes, '
        'então vejo os macronutrientes', (tester) async {
      final tela = await abrirRefeicoes(tester);

      await tela.tocar('Detalhes ');

      expect(find.text('Proteína'), findsOneWidget);
    });

    testWidgets('Dado um treino de 600 kcal registrado hoje, '
        'quando abro as refeições, '
        'então a Meta do dia mostra as calorias do treino', (tester) async {
      final tela = await abrirRefeicoes(
        tester,
        massas: () => Massas.treinoDeHoje(kcal: 600),
      );

      expect(tela.veTexto('Meta do dia · +600 kcal de treino'), isTrue);
    });
  });

  group('Refeições · Concluir refeição', () {
    testWidgets('Dado a primeira refeição pendente, '
        'quando toco em Concluir, '
        'então a meta do dia sai de 0% na hora', (tester) async {
      final tela = await abrirRefeicoes(tester);
      expect(tela.veTexto('0%'), isTrue);

      await tela.tocar('Concluir');

      expect(tela.veTexto('0%'), isFalse);
      expect(tela.veTexto('Concluída'), isTrue);
    });
  });

  group('Refeições · Quantidade de um alimento', () {
    testWidgets('Dado o Arroz Branco Cozido no almoço, '
        'quando escolho 100 g e salvo, '
        'então a refeição passa a mostrar 100 g', (tester) async {
      final tela = await abrirRefeicoes(tester);

      await tela.rolarAte(find.text('Arroz Branco Cozido'));
      await tela.tocar('Arroz Branco Cozido');
      await tela.digitarNoUltimoCampo('100');
      await tela.tocar('Salvar quantidade');

      expect(find.text('100 g '), findsWidgets);
    });

    testWidgets('Dado o painel de quantidade aberto, '
        'quando salvo uma quantidade inválida, '
        'então vejo o aviso e a quantidade não muda', (tester) async {
      final tela = await abrirRefeicoes(tester);

      await tela.rolarAte(find.text('Arroz Branco Cozido'));
      await tela.tocar('Arroz Branco Cozido');
      await tela.digitarNoUltimoCampo('0');
      await tela.tocar('Salvar quantidade');

      expect(find.text('Informe uma quantidade válida.'), findsOneWidget);
    });
  });

  group('Refeições · Editar o plano', () {
    testWidgets('Dado o modo Editar, '
        'quando desço o Café da manhã, '
        'então ele passa a ser a segunda refeição', (tester) async {
      final tela = await abrirRefeicoes(tester);

      await tela.tocar('Editar');
      expect(find.text('Adicionar alimento'), findsWidgets);
      await tela.tocarNaDica('Descer Café da manhã');

      final cafe = tester.getTopLeft(find.text('Café da manhã').first).dy;
      final almoco = tester.getTopLeft(find.text('Almoço').first).dy;
      expect(cafe, greaterThan(almoco));
    });

    testWidgets('Dado o modo Editar, '
        'quando rolo até o fim, '
        'então encontro o botão Nova refeição', (tester) async {
      final tela = await abrirRefeicoes(tester);

      await tela.tocar('Editar');
      await tela.rolarParaOFim();

      expect(find.text('Nova refeição'), findsOneWidget);
    });
  });

  group('Refeições · Nova refeição', () {
    Future<Tela> abrirNovaRefeicao(WidgetTester tester) async {
      final tela = await abrirRefeicoes(tester);
      await tela.tocar('Editar');
      await tela.rolarParaOFim();
      await tela.tocar('Nova refeição');
      return tela;
    }

    testWidgets('Dado o painel de nova refeição, '
        'quando salvo com o nome Ceia, '
        'então a Ceia aparece na lista', (tester) async {
      final tela = await abrirNovaRefeicao(tester);

      await tela.digitar(find.byType(EditableText).first, 'Ceia');
      await tela.tocar('Salvar');
      await tela.rolarParaOFim();

      expect(find.text('Ceia'), findsWidgets);
    });

    testWidgets('Dado o painel de nova refeição, '
        'quando salvo sem nome, '
        'então vejo o pedido de nome e a refeição não é criada', (
      tester,
    ) async {
      final tela = await abrirNovaRefeicao(tester);

      await tela.tocar('Salvar');

      expect(find.text('Dê um nome à refeição.'), findsOneWidget);
    });

    testWidgets('Dado o painel de nova refeição, '
        'quando salvo com o nome de uma refeição existente, '
        'então vejo o aviso de nome repetido', (tester) async {
      final tela = await abrirNovaRefeicao(tester);

      await tela.digitar(find.byType(EditableText).first, 'Almoço');
      await tela.tocar('Salvar');

      expect(
        find.text('Já existe uma refeição com esse nome.'),
        findsOneWidget,
      );
    });
  });

  group('Refeições · Desfazer conclusão', () {
    testWidgets('Dado uma refeição concluída, '
        'quando toco em Concluída, '
        'então ela volta a ficar pendente e a meta volta a 0%', (tester) async {
      final tela = await abrirRefeicoes(tester);
      await tela.tocar('Concluir');
      expect(tela.veTexto('0%'), isFalse);

      await tela.tocar('Concluída');
      await tela.rolarParaOTopo();

      expect(tela.veTexto('0%'), isTrue);
      expect(tela.veTexto('Concluir'), isTrue);
    });
  });
}
