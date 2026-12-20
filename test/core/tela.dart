import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monstro_na_dieta/app.dart';
import 'package:monstro_na_dieta/core/ui/widgets/barra_menu.dart';

import 'ambiente.dart';
import 'fakes/modelo_falso.dart';

/// Carrega a fonte do app, para o texto ter a largura real nos testes.
Future<void> prepararTelas() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fonte = FontLoader('PlusJakartaSans');
  for (final peso in [400, 500, 600, 700, 800]) {
    fonte.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$peso.ttf'));
  }
  await fonte.load();
}

/// Abre o app num celular de 360 px, com os dados locais das [massas].
///
/// Qualquer estouro de layout falha o teste.
Future<Tela> abrirTela(
  WidgetTester tester, {
  Future<void> Function(Ambiente ambiente)? massas,
  Ambiente? ambiente,
  bool comTutorial = false,
}) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final base = ambiente ?? (await tester.runAsync(Ambiente.montar))!;
  addTearDown(() => tester.runAsync(base.encerrar));
  await tester.runAsync(() async {
    await massas?.call(base);
    await base.iniciar(pularTutorial: !comTutorial);
  });

  final tela = Tela._(tester, base);
  await tester.pumpWidget(const MonstroApp());
  await tela.assentar();
  return tela;
}

/// Ações e consultas de quem usa o app: tocar, digitar, rolar e olhar a tela.
class Tela {
  Tela._(this.tester, this.ambiente);

  final WidgetTester tester;
  final Ambiente ambiente;

  /// Modelo falso do Tonhão, para combinar o que ele vai responder.
  ModeloFalso get tonhao => ambiente.tonhao;

  /// Espera o SQLite responder (ele corre fora do relógio simulado).
  Future<void> assentar({int vezes = 4}) async {
    for (var i = 0; i < vezes; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> tocarNaAba(String nome) async {
    await tester.tap(
      find.descendant(of: find.byType(BarraMenu), matching: find.text(nome)),
    );
    await assentar();
  }

  Future<void> tocar(String texto) async {
    final alvo = find.text(texto).first;
    await tester.ensureVisible(alvo);
    await tester.pump();
    await tester.tap(alvo);
    await assentar();
  }

  Future<void> tocarNaDica(String dica) async {
    await tester.tap(find.byTooltip(dica));
    await assentar();
  }

  Future<void> tocarNoRotulo(String rotulo) async {
    await tester.tap(find.bySemanticsLabel(rotulo));
    await assentar();
  }

  Future<void> digitar(Finder campo, String texto) async {
    await tester.enterText(campo, texto);
    await tester.pump();
  }

  Future<void> digitarNaChave(String chave, String texto) =>
      digitar(find.byKey(Key(chave)), texto);

  Future<void> digitarNoUltimoCampo(String texto) =>
      digitar(find.byType(TextField).last, texto);

  Future<void> rolarAte(Finder alvo) async {
    await tester.scrollUntilVisible(
      alvo,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await assentar();
  }

  Future<void> rolarParaOFim() async {
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> rolarParaOTopo() async {
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 600));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> conversarComOTonhao(String mensagem) async {
    await digitarNoUltimoCampo(mensagem);
    await tocarNaDica('Enviar');
    await assentar();
  }

  Future<void> abrirOTonhao() async {
    await tocarNoRotulo('Falar com o Tonhão');
  }

  Future<void> aplicarProposta() async {
    await tocar('Aplicar');
    await assentar();
  }

  bool veTexto(String texto) => find.text(texto).evaluate().isNotEmpty;
}
