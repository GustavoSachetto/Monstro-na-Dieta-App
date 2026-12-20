import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../core/dados/massas.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  Future<Tela> abrirConfig(WidgetTester tester) async {
    final tela = await abrirTela(tester, massas: (_) => Massas.usuarioLogado());
    await tela.tocarNaAba('Config');
    return tela;
  }

  group('Dieta · Referência diária', () {
    testWidgets('Dado a aba Config, '
        'quando ela abre, '
        'então vejo o lado Dieta com a opção Treinei malucão', (tester) async {
      await abrirConfig(tester);

      expect(find.text('Treinei malucão'), findsOneWidget);
      expect(find.text('Nome'), findsNothing);
    });

    testWidgets('Dado a referência de 2542 kcal por dia, '
        'quando troco o objetivo para Perda de gordura, '
        'então as calorias por dia mudam na hora', (tester) async {
      final tela = await abrirConfig(tester);
      await tela.rolarAte(find.text('Calorias por dia'));
      expect(find.text('2542 kcal'), findsOneWidget);

      await tela.tocar('Perda de gordura');

      expect(find.text('2542 kcal'), findsNothing);
    });
  });

  group('Dieta · Treinei malucão', () {
    testWidgets('Dado a aba Config, '
        'quando informo 500 kcal gastas e peço para repor no dia, '
        'então a Meta do dia mostra as calorias do treino', (tester) async {
      final tela = await abrirConfig(tester);

      await tela.tocar('Treinei malucão');
      await tela.digitarNoUltimoCampo('500');
      await tela.tocar('Repor no dia');
      await tela.tocarNaAba('Refeições');

      expect(tela.veTexto('Meta do dia · +500 kcal de treino'), isTrue);
    });

    testWidgets('Dado o painel de treino, '
        'quando informo um valor fora do limite, '
        'então vejo o aviso e nada é registrado', (tester) async {
      final tela = await abrirConfig(tester);

      await tela.tocar('Treinei malucão');
      await tela.digitarNoUltimoCampo('9000');
      await tela.tocar('Repor no dia');

      expect(find.text('Informe um valor entre 1 e 5000.'), findsOneWidget);
    });
  });

  group('Dieta · Dados do usuário (lado Conta)', () {
    testWidgets('Dado a aba Config, '
        'quando troco para o lado Conta, '
        'então vejo os dados pessoais no lugar da dieta', (tester) async {
      final tela = await abrirConfig(tester);

      await tela.tocar('Conta');

      expect(find.text('Nome'), findsOneWidget);
      expect(find.text('Treinei malucão'), findsNothing);
    });

    testWidgets('Dado o lado Conta, '
        'quando toco na data da última avaliação, '
        'então abre um painel com o calendário e o nome do mês inteiro', (
      tester,
    ) async {
      final tela = await abrirConfig(tester);
      await tela.tocar('Conta');

      final campoData = find.textContaining(
        RegExp(r'^[0-9]+ de [a-zç]+ de [0-9]{4}$'),
      );
      await tester.ensureVisible(campoData);
      await tester.pump();
      await tester.tap(campoData);
      await tela.assentar();

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Fev'), findsOneWidget);
    });
  });
}
