import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:monstro_na_dieta/core/database/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../core/ambiente.dart';
import '../core/dados/massas.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  late Directory pasta;

  setUp(() => pasta = Directory.systemTemp.createTempSync('monstro'));
  tearDown(() => pasta.deleteSync(recursive: true));

  Future<Tela> abrirComBancoAntigo(
    WidgetTester tester, {
    required int versao,
    List<int>? foto,
  }) async {
    final ambiente = (await tester.runAsync(() async {
      final caminho = await Massas.bancoAntigo(
        pasta,
        versao: versao,
        foto: foto,
      );
      final banco = await abrirBanco(databaseFactoryFfi, caminho);
      return Ambiente.montar(banco: banco);
    }))!;
    final tela = await abrirTela(
      tester,
      ambiente: ambiente,
      massas: (_) => Massas.usuarioLogado(),
    );
    return tela;
  }

  group('Abertura · Atualização do app com dados de uma versão antiga', () {
    testWidgets('Dado um banco da versão 3 do app, '
        'quando abro a versão atual, '
        'então a Meta do dia carrega com as refeições de antes', (
      tester,
    ) async {
      final tela = await abrirComBancoAntigo(tester, versao: 3);

      expect(find.text('Meta do dia'), findsOneWidget);
      expect(tela.veTexto('Café da manhã'), isTrue);
      expect(tela.veTexto('Arroz Branco Cozido'), isTrue);
    });

    testWidgets('Dado um banco da versão 3 com a conversa do Tonhão, '
        'quando abro a versão atual, '
        'então a conversa continua com a saudação e dá para falar de novo', (
      tester,
    ) async {
      final tela = await abrirComBancoAntigo(tester, versao: 3);

      await tela.abrirOTonhao();
      expect(find.textContaining('Fala, monstro!'), findsOneWidget);
      await tela.conversarComOTonhao('oi de novo');

      expect(find.text('oi de novo'), findsOneWidget);
      expect(find.text('Bora!'), findsOneWidget);
    });

    testWidgets('Dado um banco da versão 4 com uma foto na mensagem, '
        'quando abro a versão atual, '
        'então o app abre normalmente e a conversa continua acessível', (
      tester,
    ) async {
      final tela = await abrirComBancoAntigo(
        tester,
        versao: 4,
        foto: Massas.fotoMinima,
      );

      await tela.abrirOTonhao();

      expect(find.text('Tonhão'), findsOneWidget);
      expect(find.textContaining('Fala, monstro!'), findsOneWidget);
    });
  });
}
