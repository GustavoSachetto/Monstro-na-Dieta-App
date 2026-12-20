import 'package:flutter_test/flutter_test.dart';

import '../core/dados/massas.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  Future<Tela> abrirTreino(WidgetTester tester) async {
    final tela = await abrirTela(tester, massas: (_) => Massas.usuarioLogado());
    await tela.tocarNaAba('Treino');
    return tela;
  }

  group('Treino · Meu treino', () {
    testWidgets('Dado o plano inicial, '
        'quando abro a aba Treino, '
        'então vejo os treinos A, B e C com seus exercícios', (tester) async {
      final tela = await abrirTreino(tester);

      expect(find.text('Treino A'), findsOneWidget);
      expect(find.text('Treino B'), findsOneWidget);
      expect(find.text('Treino C'), findsOneWidget);
      expect(tela.veTexto('Supino inclinado com halteres'), isTrue);
    });
  });

  group('Treino · Catálogo de máquinas', () {
    testWidgets('Dado a aba Treino, '
        'quando toco em Máquinas, '
        'então vejo o catálogo e o botão para fotografar uma máquina', (
      tester,
    ) async {
      final tela = await abrirTreino(tester);

      await tela.tocar('Máquinas');

      expect(find.text('Fotografar máquina'), findsOneWidget);
      expect(find.text('Nenhuma máquina no catálogo.'), findsNothing);
    });
  });
}
