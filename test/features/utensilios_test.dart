import 'package:flutter_test/flutter_test.dart';

import '../core/dados/massas.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  Future<Tela> abrirUtensilios(WidgetTester tester) async {
    final tela = await abrirTela(tester, massas: (_) => Massas.usuarioLogado());
    await tela.tocarNaAba('Utensílios');
    return tela;
  }

  group('Utensílios · Recipientes e colheres', () {
    testWidgets('Dado a aba Utensílios, '
        'quando ela abre, '
        'então vejo os recipientes cadastrados', (tester) async {
      await abrirUtensilios(tester);

      expect(find.text('Marmita de vidro'), findsOneWidget);
    });

    testWidgets('Dado a aba Utensílios, '
        'quando toco em Colheres, '
        'então vejo a Colher de sopa', (tester) async {
      final tela = await abrirUtensilios(tester);

      await tela.tocar('Colheres');

      expect(find.text('Colher de sopa'), findsOneWidget);
    });
  });
}
