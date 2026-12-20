import 'package:flutter_test/flutter_test.dart';

import '../core/dados/massas.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  group('Suporte · Dúvidas ou sugestões', () {
    testWidgets('Dado o lado Conta da aba Config, '
        'quando abro Dúvidas ou sugestões e envio uma sugestão, '
        'então vejo minha mensagem e a resposta Anotado!', (tester) async {
      final tela = await abrirTela(
        tester,
        massas: (_) => Massas.usuarioLogado(),
      );
      await tela.tocarNaAba('Config');
      await tela.tocar('Conta');
      await tela.rolarAte(find.text('Dúvidas ou sugestões'));

      await tela.tocar('Dúvidas ou sugestões');
      expect(find.textContaining('Mande sua dúvida'), findsOneWidget);
      await tela.digitarNoUltimoCampo('Quero modo escuro');
      await tela.tocarNaDica('Enviar');

      expect(find.text('Quero modo escuro'), findsOneWidget);
      expect(find.textContaining('Anotado!'), findsOneWidget);
    });
  });
}
