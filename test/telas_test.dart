import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monstro_na_dieta/app.dart';
import 'package:monstro_na_dieta/core/widgets/barra_menu.dart';

import 'apoio.dart';
import 'modelo_falso.dart';

/// Abre cada tela num celular de 360 px; qualquer estouro de layout falha o teste.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final fonte = FontLoader('PlusJakartaSans');
    for (final peso in [400, 500, 600, 700, 800]) {
      fonte.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$peso.ttf'));
    }
    await fonte.load();
  });

  testWidgets('abre em Refeições e percorre as telas', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final modelo = ModeloFalso();
    final (db, app) = (await tester.runAsync(() => abrirApp(modelo: modelo)))!;
    addTearDown(() => tester.runAsync(db.close));

    Future<void> assentar() async {
      // o SQLite responde fora do relógio simulado
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    Future<void> aba(String nome) async {
      await tester.tap(
        find.descendant(of: find.byType(BarraMenu), matching: find.text(nome)),
      );
      await assentar();
    }

    Future<void> rolarAte(Finder alvo) async {
      await tester.scrollUntilVisible(
        alvo,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await assentar();
    }

    Future<void> rolarTudo() async {
      for (var i = 0; i < 8; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await tester.pumpWidget(MonstroApp(injector: app));
    await assentar();

    // campos e botões do login têm a mesma altura
    for (final alvo in [
      find.byKey(const Key('email')),
      find.byKey(const Key('senha')),
      find.ancestor(of: find.text('Entrar'), matching: find.byType(Material)),
      find.byType(OutlinedButton),
    ]) {
      expect(tester.getSize(alvo.first).height, 50, reason: '$alvo');
    }
    expect(find.text('exemplo@gmail.com'), findsOneWidget);
    expect(find.text('****'), findsOneWidget);

    // começa no login, que valida antes de entrar
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('email')), 'eu@exemplo.com');
    await tester.enterText(find.byKey(const Key('senha')), '1234');
    // o olho mostra e esconde a senha
    await tester.tap(find.byTooltip('Mostrar senha'));
    await tester.pump();
    expect(find.byTooltip('Ocultar senha'), findsOneWidget);
    await tester.tap(find.text('Entrar'));
    await assentar();
    expect(find.text('Meta do dia'), findsOneWidget);
    await tester.tap(find.text('Detalhes '));
    await assentar();
    expect(find.text('Proteína'), findsOneWidget);

    // concluir atualiza a meta na hora
    expect(find.text('0%'), findsOneWidget);
    await tester.tap(find.text('Concluir').first);
    await assentar();
    expect(find.text('0%'), findsNothing);

    // tocar num alimento permite escolher a quantidade
    await rolarAte(find.text('Arroz Branco Cozido'));
    await tester.ensureVisible(find.text('Arroz Branco Cozido').first);
    await tester.pump();
    await tester.tap(find.text('Arroz Branco Cozido').first);
    await assentar();
    await tester.enterText(find.byType(TextField).last, '100');
    await tester.tap(find.text('Salvar quantidade'));
    await assentar();
    expect(find.text('100 g '), findsWidgets);

    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 600));
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.tap(find.text('Editar'));
    await assentar();
    expect(find.text('Adicionar alimento'), findsWidgets);
    // editando, as setas trocam a ordem das refeições
    await tester.ensureVisible(find.byTooltip('Descer Café da manhã'));
    await tester.pump();
    await tester.tap(find.byTooltip('Descer Café da manhã'));
    await assentar();
    expect(app.refeicoes.refeicoes[1].nome, 'Café da manhã');
    await rolarTudo();
    await rolarAte(find.text('Nova refeição'));

    await aba('Treino');
    expect(find.text('Treino A'), findsOneWidget);
    expect(find.text('Treino C'), findsOneWidget);
    expect(find.text('Supino inclinado com halteres'), findsOneWidget);
    await tester.tap(find.text('Máquinas'));
    await assentar();
    expect(find.text('Fotografar máquina'), findsOneWidget);
    await rolarTudo();

    await aba('Utensílios');
    expect(find.text('Marmita de vidro'), findsOneWidget);
    await tester.tap(find.text('Colheres'));
    await assentar();
    expect(find.text('Colher de sopa'), findsOneWidget);

    await aba('Alimentos');
    expect(find.text('Arroz Branco Cozido'), findsOneWidget);
    await tester.tap(find.text('Arroz Branco Cozido'));
    await assentar();
    expect(find.text('Excluir'), findsOneWidget);
    // editar abre a tela preenchida e grava no mesmo item
    await tester.ensureVisible(find.text('Editar'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Editar'));
    await assentar();
    expect(find.text('Editar alimento'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Arroz integral');
    await tester.scrollUntilVisible(
      find.text('Salvar'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Salvar'));
    await assentar();
    // o título pode ter rolado para fora da tela; o que importa é o gravado
    expect(app.alimentos.ativos.map((a) => a.nome), contains('Arroz integral'));

    await aba('Config');
    expect(find.text('Treinei malucão'), findsOneWidget);
    expect(find.text('Nome'), findsNothing);
    await rolarAte(find.text('Referência diária'));
    // trocar o objetivo atualiza as calorias na hora
    await rolarAte(find.text('Calorias por dia'));
    expect(find.text('2542 kcal'), findsOneWidget);
    await tester.ensureVisible(find.text('Perda de gordura'));
    await tester.pump();
    await tester.tap(find.text('Perda de gordura'));
    await assentar();
    expect(find.text('2542 kcal'), findsNothing);
    await rolarTudo();

    // os dados do usuário ficam no lado "Conta"
    await aba('Config');
    await tester.tap(find.text('Conta'));
    await assentar();
    expect(find.text('Treinei malucão'), findsNothing);
    expect(find.text('Nome'), findsOneWidget);
    // a data abre em um painel, com o nome do mês inteiro
    final campoData = find.textContaining(
      RegExp(r'^[0-9]+ de [a-zç]+ de [0-9]{4}$'),
    );
    await tester.ensureVisible(campoData);
    await tester.pump();
    await tester.tap(campoData);
    await assentar();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Fev'), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar'));
    await assentar();

    await rolarAte(find.text('Alterar senha'));
    await rolarTudo();

    await aba('Refeições');
    await tester.tap(find.bySemanticsLabel('Falar com o Tonhão'));
    await assentar();
    expect(find.text('Tonhão'), findsOneWidget);
    expect(find.text('Hoje'), findsOneWidget);

    // o agente (modelo de mentira) propõe, e aplicar muda o app
    modelo.roteiro([
      ('registrar_treino_calorias', {'kcal': 500}),
    ], 'Confirma aí.');
    await tester.enterText(find.byType(TextField).last, 'treinei 500');
    await tester.pump();
    await tester.tap(find.byTooltip('Enviar'));
    await assentar();
    await assentar();
    expect(find.text('Registrar treino'), findsOneWidget);
    await tester.tap(find.text('Aplicar'));
    await assentar();
    await assentar();
    expect(find.text('Aplicado'), findsOneWidget);
    await tester.tap(find.text('Ver detalhes'));
    await assentar();
    expect(find.text('1. Registrar treino'), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar'));
    await assentar();
    expect(find.text('Voltar atrás'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));

    // áudio: segura, arrasta até o cadeado, pausa, continua e envia
    await tester.enterText(find.byType(TextField).last, '');
    await tester.pump();
    final dedo = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Gravar áudio')),
    );
    await assentar();
    expect(find.text('‹ arraste até o cadeado'), findsOneWidget);
    await dedo.moveBy(const Offset(-70, 0));
    await dedo.up();
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byTooltip('Pausar gravação'));
    await tester.pump();
    expect(find.text('Pausado'), findsOneWidget);
    await tester.tap(find.byTooltip('Continuar gravação'));
    await tester.pump();
    await tester.tap(find.byTooltip('Enviar áudio'));
    await assentar();
    await tester.tap(find.byTooltip('Ouvir áudio'));
    await assentar();
    expect(find.byTooltip('Pausar áudio'), findsOneWidget);

    // sair volta ao login; o botão do Google (simulado) entra de novo
    await tester.tap(find.text('Voltar'));
    await assentar();
    await aba('Config');
    await tester.tap(find.text('Conta'));
    await assentar();
    // suporte: um botão abaixo de sair abre a conversa
    await rolarAte(find.text('Dúvidas ou sugestões'));
    await tester.ensureVisible(find.text('Dúvidas ou sugestões'));
    await tester.pump();
    await tester.tap(find.text('Dúvidas ou sugestões'));
    await assentar();
    await tester.enterText(find.byType(TextField).last, 'Quero modo escuro');
    await tester.tap(find.byTooltip('Enviar'));
    await assentar();
    expect(find.text('Quero modo escuro'), findsOneWidget);
    expect(find.textContaining('Anotado!'), findsOneWidget);
    await tester.tap(find.text('Voltar'));
    await assentar();
    await rolarAte(find.text('Sair da conta'));
    await tester.ensureVisible(find.text('Sair da conta'));
    await tester.pump();
    await tester.tap(find.text('Sair da conta'));
    await assentar();
    // pede confirmação; cancelar mantém a conta aberta
    await tester.tap(find.text('Cancelar'));
    await assentar();
    expect(find.text('Continuar com o Google'), findsNothing);
    await tester.tap(find.text('Sair da conta'));
    await assentar();
    await tester.tap(find.text('Sim, sair'));
    await assentar();
    expect(find.text('Continuar com o Google'), findsOneWidget);
    await tester.tap(find.text('Continuar com o Google'));
    await tester.pump(const Duration(seconds: 1));
    await assentar();
    await assentar();
    expect(find.text('Meta do dia · +500 kcal de treino'), findsOneWidget);
  });
}
