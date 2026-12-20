import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:monstro_na_dieta/core/injection/injection.dart';
import 'package:monstro_na_dieta/core/log/entity/log_repository.dart';
import 'package:monstro_na_dieta/core/log/entity/nivel_log.dart';

import '../core/dados/massas.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  Future<List<Object?>> eventosGravados(WidgetTester tester) async {
    final repo = getIt<LogRepository>();
    final eventos = (await tester.runAsync(repo.eventos))!;
    return [for (final e in eventos) jsonEncode(e.toJson())];
  }

  group('Logs · Registro de uso no aparelho', () {
    testWidgets('Dado o app aberto, '
        'quando concluo uma refeição, '
        'então fica gravado um evento de sucesso da categoria refeicoes', (
      tester,
    ) async {
      final tela = await abrirTela(
        tester,
        massas: (_) => Massas.usuarioLogado(),
      );

      await tela.tocar('Concluir');

      final eventos = (await tester.runAsync(getIt<LogRepository>().eventos))!;
      expect(
        eventos.any(
          (e) => e.categoria == 'refeicoes' && e.nivel == NivelLog.sucesso,
        ),
        isTrue,
      );
    });

    testWidgets('Dado o login aberto, '
        'quando entro com e-mail e senha, '
        'então nenhum evento gravado contém o e-mail nem a senha', (
      tester,
    ) async {
      final tela = await abrirTela(tester);

      await tela.digitarNaChave('email', 'segredo@exemplo.com');
      await tela.digitarNaChave('senha', 'senha-secreta');
      await tela.tocar('Entrar');

      final gravados = (await eventosGravados(tester)).join();
      expect(gravados, isNotEmpty);
      expect(gravados, isNot(contains('segredo@')));
      expect(gravados, isNot(contains('senha-secreta')));
    });

    testWidgets('Dado um uso sem nenhuma falha, '
        'quando monto o lote para enviar ao servidor, '
        'então o lote não leva eventos de sucesso', (tester) async {
      final tela = await abrirTela(
        tester,
        massas: (_) => Massas.usuarioLogado(),
      );
      await tela.tocar('Concluir');

      final lotes = (await tester.runAsync(
        getIt<LogRepository>().montarLotes,
      ))!;

      for (final lote in lotes) {
        expect(lote.eventos.every((e) => e.nivel == NivelLog.erro), isTrue);
      }
    });
  });
}
