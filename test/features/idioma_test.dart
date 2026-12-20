import 'package:flutter_test/flutter_test.dart';

import '../core/dados/massas.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  group('Idioma · Trocar o idioma do app', () {
    testWidgets('Dado o app em português, '
        'quando escolho English em Config, '
        'então as abas e os textos passam para o inglês', (tester) async {
      final tela = await abrirTela(
        tester,
        massas: (_) => Massas.usuarioLogado(),
      );
      await tela.tocarNaAba('Config');
      await tela.tocar('Conta');

      await tela.rolarAte(find.text('English'));
      await tela.tocar('English');

      expect(find.text('Português'), findsOneWidget);
      expect(tela.veTexto('Config'), isFalse);
      expect(tela.veTexto('Meals'), isTrue);
    });
  });
}
