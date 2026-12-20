import 'package:flutter_test/flutter_test.dart';

import '../core/dados/massas.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  Future<Tela> abrirComTutorial(WidgetTester tester) => abrirTela(
    tester,
    comTutorial: true,
    massas: (_) => Massas.usuarioLogado(),
  );

  group('Tutorial · Guia do primeiro acesso', () {
    testWidgets('Dado o primeiro acesso, '
        'quando o app abre, '
        'então o guia começa pelo primeiro passo', (tester) async {
      final tela = await abrirComTutorial(tester);

      expect(tela.veTexto('Primeiro: quem é você, monstro?'), isTrue);
    });

    testWidgets('Dado o guia aberto, '
        'quando toco em Próximo, '
        'então vejo o segundo passo', (tester) async {
      final tela = await abrirComTutorial(tester);

      await tela.tocar('Próximo');

      expect(tela.veTexto('Biotipo e meta'), isTrue);
      expect(tela.veTexto('Primeiro: quem é você, monstro?'), isFalse);
    });

    testWidgets('Dado o guia aberto, '
        'quando toco em Pular, '
        'então o guia some e o app fica livre', (tester) async {
      final tela = await abrirComTutorial(tester);

      await tela.tocar('Pular');

      expect(tela.veTexto('Primeiro: quem é você, monstro?'), isFalse);
      expect(tela.veTexto('Meta do dia'), isTrue);
    });

    testWidgets('Dado o guia no último passo, '
        'quando toco em Começar, '
        'então o guia termina', (tester) async {
      final tela = await abrirComTutorial(tester);

      for (var i = 0; i < 5; i++) {
        await tela.tocar('Próximo');
      }
      expect(tela.veTexto('Refeições e eu, o Tonhão'), isTrue);
      await tela.tocar('Começar');

      expect(tela.veTexto('Refeições e eu, o Tonhão'), isFalse);
    });
  });
}
