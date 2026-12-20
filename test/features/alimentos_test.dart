import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../core/dados/massas.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  Future<Tela> abrirAlimentos(
    WidgetTester tester, {
    Future<void> Function()? massas,
  }) async {
    final tela = await abrirTela(
      tester,
      massas: (_) async {
        await Massas.usuarioLogado();
        await massas?.call();
      },
    );
    await tela.tocarNaAba('Alimentos');
    return tela;
  }

  group('Alimentos · Lista', () {
    testWidgets('Dado os alimentos iniciais, '
        'quando abro a aba Alimentos, '
        'então vejo o Arroz Branco Cozido', (tester) async {
      await abrirAlimentos(tester);

      expect(find.text('Arroz Branco Cozido'), findsOneWidget);
    });

    testWidgets('Dado um alimento cadastrado antes, '
        'quando abro a aba Alimentos, '
        'então ele aparece na lista', (tester) async {
      final tela = await abrirAlimentos(
        tester,
        massas: () => Massas.alimento(nome: 'Tapioca', kcal: 240),
      );

      await tela.rolarAte(find.text('Tapioca'));

      expect(find.text('Tapioca'), findsOneWidget);
    });
  });

  group('Alimentos · Editar', () {
    testWidgets('Dado o detalhe do Arroz Branco Cozido, '
        'quando mudo o nome para Arroz integral e salvo, '
        'então a lista mostra o novo nome', (tester) async {
      final tela = await abrirAlimentos(tester);

      await tela.tocar('Arroz Branco Cozido');
      expect(find.text('Excluir'), findsOneWidget);
      await tela.tocar('Editar');
      expect(find.text('Editar alimento'), findsOneWidget);
      await tela.digitar(find.byType(TextField).first, 'Arroz integral');
      await tester.scrollUntilVisible(
        find.text('Salvar'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tela.tocar('Salvar');

      await tela.rolarAte(find.text('Arroz integral'));
      expect(find.text('Arroz integral'), findsOneWidget);
      expect(find.text('Arroz Branco Cozido'), findsNothing);
    });
  });
}
