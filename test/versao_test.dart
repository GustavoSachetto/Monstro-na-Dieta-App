import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monstro_na_dieta/core/ui/widgets/versao.dart';

void main() {
  testWidgets('tocar na versão mostra o que o app faz', (tester) async {
    dotenv.loadFromString(
      envString: 'APP_VERSION=1.2.3\nAPP_DESCRICAO="Dieta\\nTreino"',
    );
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: VersaoApp())),
    );
    await tester.tap(find.text('Versão 1.2.3'));
    await tester.pumpAndSettle();
    expect(find.text('Sobre o app'), findsOneWidget);
    expect(find.text('Dieta\nTreino'), findsOneWidget);
  });
}
