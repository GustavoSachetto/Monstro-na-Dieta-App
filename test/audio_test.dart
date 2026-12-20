import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:monstro_na_dieta/features/assistente/domain/entity/audio.dart';
import 'package:monstro_na_dieta/features/assistente/domain/usecase/gravar_audio_usecase.dart';
import 'package:monstro_na_dieta/features/assistente/presentation/bloc/gravacao_bloc.dart';

import 'apoio.dart';
import 'audio_falso.dart';

void main() {
  late GravadorFalso gravador;
  late GravacaoBloc g;
  late List<int> enviados;

  setUp(() {
    gravador = GravadorFalso();
    enviados = [];
    g = GravacaoBloc(loggerMudo(), GravarAudioUseCase(gravador))
      ..aoEnviar = (_, segundos) async => enviados.add(segundos);
  });

  testWidgets('segurar grava e soltar envia; toque curto descarta', (t) async {
    await g.iniciar();
    expect(await g.soltar(), Aviso.curto);
    expect(enviados, isEmpty);

    await g.iniciar();
    await t.pump(const Duration(seconds: 3));
    await g.soltar();
    expect(enviados, [3]);
    expect(g.estado, EstadoGravacao.ocioso);
  });

  testWidgets('travada, pausa, continua e para no limite de 10 minutos', (
    t,
  ) async {
    await g.iniciar();
    await t.pump(const Duration(seconds: 2));
    g.travar();
    expect(await g.soltar(), Aviso.nenhum); // soltar não envia
    await g.pausar();
    await t.pump(const Duration(seconds: 30));
    expect(g.segundos, 2);
    await g.retomar();
    await t.pump(limiteDeAudio);
    expect(g.segundos, 600);
    expect(g.pausada, isTrue);
    await g.retomar();
    expect(g.pausada, isTrue);
    expect(enviados, isEmpty);
    await g.enviar();
    expect(enviados, [600]);
    expect(gravador.chamadas, [
      'iniciar',
      'pausar',
      'retomar',
      'pausar',
      'parar',
    ]);
  });

  testWidgets('sem permissão ou soltando antes, nada fica gravando', (t) async {
    gravador.permitido = false;
    expect(await g.iniciar(), Aviso.semPermissao);
    expect(g.estado, EstadoGravacao.ocioso);

    gravador.permitido = true;
    final abrindo = g.iniciar();
    await g.soltar();
    await abrindo;
    expect(g.estado, EstadoGravacao.ocioso);
    expect(gravador.chamadas.last, 'descartar');
  });

  test('áudio grande é guardado em pedaços e volta inteiro', () async {
    final tocador = TocadorFalso();
    final (db, app) = await abrirApp(tocador: tocador);
    final bytes = Uint8List.fromList(List.generate(2600000, (i) => i % 251));
    await app.assistente.enviarAudio(
      AudioGravado(bytes: bytes, mime: 'audio/mp4'),
      600,
    );
    final m = app.assistente.mensagens.lastWhere((m) => m.temAudio);
    expect(await db.query('mensagem_audio'), hasLength(6));
    expect(await app.reproducao.alternar(m.id!), isTrue);
    expect(tocador.chamadas, ['tocar 2600000']);
    await app.reproducao.alternar(m.id!);
    expect(app.reproducao.tocando, isFalse);
    tocador.fimDoAudio.add(null);
    expect(app.reproducao.id, isNull);
    await db.close();
  });
}
