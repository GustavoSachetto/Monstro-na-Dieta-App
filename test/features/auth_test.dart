import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dados/massas.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  group('Auth · Entrar no app', () {
    testWidgets('Dado que não há sessão, '
        'quando abro o app, '
        'então vejo o login com campos e botões da mesma altura', (
      tester,
    ) async {
      final tela = await abrirTela(tester);

      expect(tela.veTexto('Entrar'), isTrue);
      expect(find.text('exemplo@gmail.com'), findsOneWidget);
      expect(find.text('****'), findsOneWidget);
      for (final alvo in [
        find.byKey(const Key('email')),
        find.byKey(const Key('senha')),
        find.ancestor(of: find.text('Entrar'), matching: find.byType(Material)),
        find.byType(OutlinedButton),
      ]) {
        expect(tester.getSize(alvo.first).height, 50, reason: '$alvo');
      }
    });

    testWidgets('Dado o login aberto, '
        'quando toco em Entrar sem preencher, '
        'então vejo o aviso de e-mail inválido e continuo no login', (
      tester,
    ) async {
      final tela = await abrirTela(tester);

      await tester.tap(find.text('Entrar'));
      await tester.pump();

      expect(find.text('Informe um e-mail válido.'), findsOneWidget);
      expect(tela.veTexto('Meta do dia'), isFalse);
    });

    testWidgets('Dado o login aberto, '
        'quando toco no olho da senha, '
        'então a senha é mostrada e depois escondida de novo', (tester) async {
      final tela = await abrirTela(tester);

      await tela.tocarNaDica('Mostrar senha');
      expect(find.byTooltip('Ocultar senha'), findsOneWidget);

      await tela.tocarNaDica('Ocultar senha');
      expect(find.byTooltip('Mostrar senha'), findsOneWidget);
    });

    testWidgets('Dado o login aberto, '
        'quando entro com e-mail e senha, '
        'então vejo a Meta do dia e a senha não fica guardada', (tester) async {
      final tela = await abrirTela(tester);

      await tela.digitarNaChave('email', 'eu@exemplo.com');
      await tela.digitarNaChave('senha', '1234');
      await tela.tocar('Entrar');

      expect(find.text('Meta do dia'), findsOneWidget);
      final guardado = await tester.runAsync(
        () => tela.ambiente.banco.query('sessao'),
      );
      expect(guardado.toString(), isNot(contains('1234')));
    });

    testWidgets('Dado que já entrei antes, '
        'quando abro o app de novo, '
        'então vou direto para a Meta do dia', (tester) async {
      final tela = await abrirTela(
        tester,
        massas: (_) => Massas.usuarioLogado(),
      );

      expect(tela.veTexto('Meta do dia'), isTrue);
      expect(tela.veTexto('Continuar com o Google'), isFalse);
    });
  });

  group('Auth · Sobre o app', () {
    testWidgets('Dado o login aberto, '
        'quando toco na versão, '
        'então vejo a descrição do que o app faz', (tester) async {
      dotenv.loadFromString(
        envString: 'APP_VERSION=1.2.3\nAPP_DESCRICAO="Dieta\\nTreino"',
      );
      final tela = await abrirTela(tester);

      await tela.tocar('Versão 1.2.3');

      expect(find.text('Sobre o app'), findsOneWidget);
      expect(find.text('Dieta\nTreino'), findsOneWidget);
    });
  });

  group('Auth · Sair da conta', () {
    Future<Tela> abrirContaLogada(WidgetTester tester) async {
      final tela = await abrirTela(
        tester,
        massas: (_) => Massas.usuarioLogado(),
      );
      await tela.tocarNaAba('Config');
      await tela.tocar('Conta');
      await tela.rolarAte(find.text('Sair da conta'));
      return tela;
    }

    testWidgets('Dado a conta aberta, '
        'quando peço para sair e cancelo, '
        'então continuo logado', (tester) async {
      final tela = await abrirContaLogada(tester);

      await tela.tocar('Sair da conta');
      await tela.tocar('Cancelar');

      expect(tela.veTexto('Continuar com o Google'), isFalse);
    });

    testWidgets('Dado a conta aberta, '
        'quando peço para sair e confirmo, '
        'então volto ao login e posso entrar pelo Google', (tester) async {
      final tela = await abrirContaLogada(tester);

      await tela.tocar('Sair da conta');
      await tela.tocar('Sim, sair');
      expect(find.text('Continuar com o Google'), findsOneWidget);

      await tester.tap(find.text('Continuar com o Google'));
      await tester.pump(const Duration(seconds: 1));
      await tela.assentar(vezes: 8);

      expect(find.text('Meta do dia'), findsOneWidget);
    });
  });
}
