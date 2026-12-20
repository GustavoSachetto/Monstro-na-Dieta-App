import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:monstro_na_dieta/core/error/exceptions.dart';
import 'package:monstro_na_dieta/features/assistente/data/repository/modelo_gemini.dart';

import '../core/ambiente.dart';
import '../core/dados/massas.dart';
import '../core/fakes/aparelho_falso.dart';
import '../core/fakes/modelo_falso.dart';
import '../core/tela.dart';

void main() {
  setUpAll(prepararTelas);

  Future<Tela> abrirChat(
    WidgetTester tester, {
    Ambiente? ambiente,
    Future<void> Function()? massas,
  }) async {
    final tela = await abrirTela(
      tester,
      ambiente: ambiente,
      massas: (_) async {
        await Massas.usuarioLogado();
        await massas?.call();
      },
    );
    await tela.abrirOTonhao();
    return tela;
  }

  Future<Ambiente> ambienteComGemini(
    WidgetTester tester,
    Future<String> Function(Map<String, Object?> corpo, String? chave) remoto, {
    String chave = 'abc',
    List<String> reservas = const [],
  }) async {
    final modelo = ModeloGemini(
      RemotoSimulado(remoto),
      loggerMudo(),
      chave: chave,
      modelo: 'principal',
      reservas: reservas,
    );
    return (await tester.runAsync(() => Ambiente.montar(modelo: modelo)))!;
  }

  String respostaDe(String texto) => jsonEncode({
    'steps': [
      {
        'type': 'model_output',
        'content': [
          {'type': 'text', 'text': texto},
        ],
      },
    ],
  });

  group('Assistente · Conversa com o Tonhão', () {
    testWidgets('Dado um usuário logado, '
        'quando abro o Tonhão, '
        'então vejo a saudação inicial e o separador Hoje', (tester) async {
      final tela = await abrirChat(tester);

      expect(find.text('Tonhão'), findsOneWidget);
      expect(find.text('Hoje'), findsOneWidget);
      expect(tela.veTexto('Fala, monstro! Sou o Tonhão.'), isFalse);
      expect(find.textContaining('Fala, monstro!'), findsOneWidget);
    });

    testWidgets('Dado o chat aberto, '
        'quando mando uma pergunta, '
        'então vejo a pergunta e a resposta do Tonhão', (tester) async {
      final tela = await abrirChat(tester);
      tela.tonhao.roteiro(const [], 'Faltam 800 kcal para a meta.');
      tela.tonhao.respostas.removeAt(0);

      await tela.conversarComOTonhao('Quanto falta para a meta?');

      expect(find.text('Quanto falta para a meta?'), findsOneWidget);
      expect(find.text('Faltam 800 kcal para a meta.'), findsOneWidget);
    });

    testWidgets('Dado que o modelo copiou a anotação interna da proposta, '
        'quando ele responde, '
        'então a conversa mostra só o texto, sem a anotação', (tester) async {
      final tela = await abrirChat(tester);
      tela.tonhao.roteiro(
        const [],
        'Li a tabela.\n[Proposta: Cadastrar Pão. Situação: x]',
      );
      tela.tonhao.respostas.removeAt(0);

      await tela.conversarComOTonhao('leia');

      expect(find.text('Li a tabela.'), findsOneWidget);
      expect(find.textContaining('[Proposta'), findsNothing);
    });

    testWidgets('Dado uma conversa antiga com 14 trocas, '
        'quando mando uma nova pergunta, '
        'então o modelo recebe só as mensagens recentes e a conversa segue', (
      tester,
    ) async {
      final tela = await abrirChat(
        tester,
        massas: () => Massas.conversaComOTonhao(pares: 14),
      );

      await tela.conversarComOTonhao('e agora?');

      expect(find.text('Bora!'), findsOneWidget);
      expect(tela.tonhao.entradas.last.length, lessThanOrEqualTo(6));
      expect(tela.tonhao.resumidos, isNotEmpty);
    });
  });

  group('Assistente · Propostas de mudança', () {
    testWidgets('Dado que o Tonhão propõe registrar um treino de 500 kcal, '
        'quando ainda não toquei em Aplicar, '
        'então vejo a proposta e o treino ainda não foi registrado', (
      tester,
    ) async {
      final tela = await abrirChat(tester);
      tela.tonhao.roteiro([
        ('registrar_treino_calorias', {'kcal': 500}),
      ], 'Preparei, confirma aí.');

      await tela.conversarComOTonhao('treinei 500');
      await tela.tocar('Voltar');

      expect(tela.veTexto('Meta do dia · +500 kcal de treino'), isFalse);
    });

    testWidgets('Dado uma proposta de treino, '
        'quando toco em Aplicar, '
        'então ela fica Aplicada e a Meta do dia mostra o treino', (
      tester,
    ) async {
      final tela = await abrirChat(tester);
      tela.tonhao.roteiro([
        ('registrar_treino_calorias', {'kcal': 500}),
      ], 'Confirma aí.');
      await tela.conversarComOTonhao('treinei 500');
      expect(find.text('Registrar treino'), findsOneWidget);

      await tela.aplicarProposta();
      expect(find.text('Aplicado'), findsOneWidget);
      await tela.tocar('Voltar');

      expect(tela.veTexto('Meta do dia · +500 kcal de treino'), isTrue);
    });

    testWidgets('Dado uma proposta de treino, '
        'quando toco em Cancelar, '
        'então ela fica Cancelada e nada muda no app', (tester) async {
      final tela = await abrirChat(tester);
      tela.tonhao.roteiro([
        ('registrar_treino_calorias', {'kcal': 500}),
      ], 'Confirma aí.');
      await tela.conversarComOTonhao('treinei 500');

      await tela.tocar('Cancelar');
      expect(find.text('Cancelado'), findsOneWidget);
      await tela.tocar('Voltar');

      expect(tela.veTexto('Meta do dia · +500 kcal de treino'), isFalse);
    });

    testWidgets('Dado uma proposta aplicada, '
        'quando toco em Ver detalhes, '
        'então vejo o painel com a mudança numerada', (tester) async {
      final tela = await abrirChat(tester);
      tela.tonhao.roteiro([
        ('registrar_treino_calorias', {'kcal': 500}),
      ], 'Confirma aí.');
      await tela.conversarComOTonhao('treinei 500');
      await tela.aplicarProposta();

      await tela.tocar('Ver detalhes');

      expect(find.text('1. Registrar treino'), findsOneWidget);
    });

    testWidgets('Dado uma proposta aplicada, '
        'quando toco em Voltar atrás, '
        'então o Tonhão avisa que voltou e o treino sai da Meta do dia', (
      tester,
    ) async {
      final tela = await abrirChat(tester);
      tela.tonhao.roteiro([
        ('registrar_treino_calorias', {'kcal': 500}),
      ], 'Confirma aí.');
      await tela.conversarComOTonhao('treinei 500');
      await tela.aplicarProposta();

      await tela.tocar('Voltar atrás');
      expect(find.text('Voltei como estava antes.'), findsOneWidget);
      expect(find.text('Desfeito'), findsOneWidget);
      await tela.tocar('Voltar');

      expect(tela.veTexto('Meta do dia · +500 kcal de treino'), isFalse);
    });

    testWidgets('Dado duas propostas de treino aplicadas em sequência, '
        'quando olho o chat, '
        'então só a mais recente oferece Voltar atrás', (tester) async {
      final tela = await abrirChat(tester);
      for (final kcal in [300, 400]) {
        tela.tonhao.roteiro([
          ('registrar_treino_calorias', {'kcal': kcal}),
        ], 'Confirma?');
        await tela.conversarComOTonhao('treinei $kcal');
        await tela.aplicarProposta();
      }

      expect(find.text('Voltar atrás'), findsOneWidget);
      await tela.tocar('Voltar atrás');
      await tela.tocar('Voltar');

      expect(tela.veTexto('Meta do dia · +300 kcal de treino'), isTrue);
    });

    testWidgets('Dado a proposta de trocar o arroz por macarrão no almoço, '
        'quando aplico, '
        'então o almoço passa a ter Macarrão Cozido no lugar do arroz', (
      tester,
    ) async {
      final tela = await abrirChat(tester);
      tela.tonhao.roteiro([
        (
          'trocar_alimento',
          {'refeicao': 'Almoço', 'remover': 'arroz', 'adicionar': 'macarrão'},
        ),
      ], 'Confirma?');
      await tela.conversarComOTonhao('troca o arroz');
      await tela.aplicarProposta();
      await tela.tocar('Voltar');

      await tela.rolarAte(find.text('Macarrão Cozido').first);

      expect(find.text('Macarrão Cozido'), findsWidgets);
      expect(find.text('Arroz Branco Cozido'), findsNothing);
    });

    testWidgets('Dado que o Tonhão devolve argumentos inválidos, '
        'quando ele responde, '
        'então não aparece proposta nenhuma e a fala dele continua', (
      tester,
    ) async {
      final tela = await abrirChat(tester);
      tela.tonhao.roteiro([
        ('atualizar_peso', {'peso_kg': 5}),
        ('excluir_refeicao', {'refeicao': 'brunch'}),
        ('ferramenta_inventada', {}),
      ], 'Não deu.');

      await tela.conversarComOTonhao('faz aí');

      expect(find.text('Não deu.'), findsOneWidget);
      expect(find.text('Aplicar'), findsNothing);
    });
  });

  group('Assistente · Várias mudanças em um cartão', () {
    Future<Tela> proporLote(WidgetTester tester) async {
      final tela = await abrirChat(tester);
      tela.tonhao.roteiro([
        (
          'criar_refeicao',
          {
            'nome': 'Ceia',
            'percentual': 10,
            'alimentos': ['aveia'],
          },
        ),
        (
          'cadastrar_alimento',
          {
            'nome': 'Tapioca',
            'quantidade_referencia': 100,
            'unidade': 'g',
            'kcal': 240,
            'proteina_g': 0,
            'carbo_g': 60,
            'gordura_g': 0,
          },
        ),
        ('atualizar_meta', {'objetivo': 'massa'}),
        ('atualizar_peso', {'peso_kg': 80}),
        (
          'adicionar_exercicio',
          {'exercicio': 'Flexão', 'repeticao': '3 x 30s', 'treino': 'C'},
        ),
        ('marcar_exercicio', {'exercicio': 'Peck deck', 'concluido': true}),
      ], 'Confirma aí.');
      await tela.conversarComOTonhao('várias coisas');
      return tela;
    }

    testWidgets('Dado seis mudanças pedidas de uma vez, '
        'quando o Tonhão responde, '
        'então elas vêm em um único cartão de 6 mudanças', (tester) async {
      await proporLote(tester);

      expect(find.text('6 mudanças'), findsOneWidget);
      expect(find.text('Aplicar'), findsOneWidget);
    });

    testWidgets('Dado o cartão de 6 mudanças, '
        'quando aplico, '
        'então refeição, alimento e treino novos aparecem nas telas', (
      tester,
    ) async {
      final tela = await proporLote(tester);

      await tela.aplicarProposta();
      await tela.tocar('Voltar');
      await tela.rolarParaOFim();
      expect(find.text('Ceia'), findsWidgets);
      await tela.tocarNaAba('Alimentos');
      await tela.rolarAte(find.text('Tapioca'));
      expect(find.text('Tapioca'), findsOneWidget);
      await tela.tocarNaAba('Treino');
      await tela.tocar('Treino C');
      expect(tela.veTexto('Flexão'), isTrue);
    });

    testWidgets('Dado o cartão de 6 mudanças aplicado, '
        'quando toco em Voltar atrás, '
        'então a Ceia e a Tapioca somem como se nada tivesse acontecido', (
      tester,
    ) async {
      final tela = await proporLote(tester);
      await tela.aplicarProposta();

      await tela.tocar('Voltar atrás');
      await tela.tocar('Voltar');
      await tela.rolarParaOFim();
      expect(find.text('Ceia'), findsNothing);
      await tela.tocarNaAba('Alimentos');
      expect(find.text('Tapioca'), findsNothing);
    });

    testWidgets('Dado um cartão com treino e a conclusão do Café da manhã, '
        'quando concluo o café pela tela antes de aplicar, '
        'então o cartão não é aplicado e o treino também não é registrado', (
      tester,
    ) async {
      final tela = await abrirChat(tester);
      tela.tonhao.roteiro([
        ('registrar_treino_calorias', {'kcal': 500}),
        ('concluir_refeicao', {'refeicao': 'Café da manhã'}),
      ], 'Confirma?');
      await tela.conversarComOTonhao('treinei e comi o café');
      await tela.tocar('Voltar');
      await tela.tocar('Concluir');
      await tela.abrirOTonhao();

      await tela.aplicarProposta();
      expect(find.text('Não aplicado'), findsOneWidget);
      await tela.tocar('Voltar');

      expect(tela.veTexto('Meta do dia · +500 kcal de treino'), isFalse);
    });
  });

  group('Assistente · Erros do Gemini', () {
    testWidgets('Dado que falta a chave do Gemini, '
        'quando mando uma mensagem, '
        'então o Tonhão explica o que falta configurar', (tester) async {
      final ambiente = await ambienteComGemini(
        tester,
        (_, _) async => '{}',
        chave: '',
      );
      final tela = await abrirChat(tester, ambiente: ambiente);

      await tela.conversarComOTonhao('oi');

      expect(find.textContaining('falta a chave do Gemini'), findsOneWidget);
    });

    testWidgets('Dado que o modelo principal está lotado, '
        'quando mando uma mensagem, '
        'então o Tonhão responde pelo modelo reserva', (tester) async {
      final tentados = <String>[];
      final ambiente = await ambienteComGemini(tester, (corpo, _) async {
        final nome = corpo['model'] as String;
        tentados.add(nome);
        if (nome == 'principal') {
          throw ServerException('{}', statusCode: 503);
        }
        return respostaDe('oi do $nome');
      }, reservas: ['reserva']);
      final tela = await abrirChat(tester, ambiente: ambiente);

      await tela.conversarComOTonhao('oi');

      expect(find.text('oi do reserva'), findsOneWidget);
      expect(tentados, ['principal', 'reserva']);
    });

    testWidgets('Dado que todos os modelos estão lotados, '
        'quando mando uma mensagem, '
        'então o Tonhão avisa que o Gemini está lotado', (tester) async {
      final ambiente = await ambienteComGemini(
        tester,
        (_, _) async => throw ServerException('{}', statusCode: 503),
        reservas: ['reserva'],
      );
      final tela = await abrirChat(tester, ambiente: ambiente);

      await tela.conversarComOTonhao('oi');

      expect(find.textContaining('lotado agora'), findsOneWidget);
    });

    testWidgets('Dado que o Gemini recusa a chave, '
        'quando mando uma mensagem, '
        'então o Tonhão avisa da chave recusada e não tenta o modelo reserva', (
      tester,
    ) async {
      final tentados = <String>[];
      final ambiente = await ambienteComGemini(tester, (corpo, _) async {
        tentados.add(corpo['model'] as String);
        throw ServerException('{}', statusCode: 401);
      }, reservas: ['reserva']);
      final tela = await abrirChat(tester, ambiente: ambiente);

      await tela.conversarComOTonhao('oi');

      expect(
        find.textContaining('chave do Gemini foi recusada'),
        findsOneWidget,
      );
      expect(tentados, ['principal']);
    });

    testWidgets('Dado que o Gemini limita o uso, '
        'quando mando uma mensagem, '
        'então o Tonhão pede para esperar um pouco', (tester) async {
      final ambiente = await ambienteComGemini(
        tester,
        (_, _) async => throw ServerException('{}', statusCode: 429),
      );
      final tela = await abrirChat(tester, ambiente: ambiente);

      await tela.conversarComOTonhao('oi');

      expect(find.textContaining('limite de uso'), findsOneWidget);
    });

    testWidgets('Dado que o Gemini responde algo que não é JSON, '
        'quando mando uma mensagem, '
        'então o Tonhão avisa que o Gemini não respondeu direito', (
      tester,
    ) async {
      final ambiente = await ambienteComGemini(
        tester,
        (_, _) async => 'isto não é json',
      );
      final tela = await abrirChat(tester, ambiente: ambiente);

      await tela.conversarComOTonhao('oi');

      expect(find.textContaining('não respondeu direito'), findsOneWidget);
    });
  });

  group('Assistente · Mensagem de áudio', () {
    testWidgets('Dado o chat aberto, '
        'quando seguro o microfone, arrasto até o cadeado, pauso, continuo e envio, '
        'então o áudio vai para a conversa e posso ouvi-lo', (tester) async {
      final tela = await abrirChat(tester);

      final dedo = await tester.startGesture(
        tester.getCenter(find.bySemanticsLabel('Gravar áudio')),
      );
      await tela.assentar();
      expect(find.text('‹ arraste até o cadeado'), findsOneWidget);
      await dedo.moveBy(const Offset(-70, 0));
      await dedo.up();
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.byTooltip('Pausar gravação'));
      await tester.pump();
      expect(find.text('Pausado'), findsOneWidget);
      await tester.tap(find.byTooltip('Continuar gravação'));
      await tester.pump();
      await tela.tocarNaDica('Enviar áudio');
      expect(find.byTooltip('Ouvir áudio'), findsOneWidget);

      await tela.tocarNaDica('Ouvir áudio');
      expect(find.byTooltip('Pausar áudio'), findsOneWidget);
      expect(tela.ambiente.tocador.chamadas, isNotEmpty);
    });

    testWidgets('Dado que o aparelho nega o microfone, '
        'quando tento gravar, '
        'então vejo o aviso para liberar o microfone', (tester) async {
      final ambiente = (await tester.runAsync(
        () => Ambiente.montar(microfonePermitido: false),
      ))!;
      final tela = await abrirChat(tester, ambiente: ambiente);

      final dedo = await tester.startGesture(
        tester.getCenter(find.bySemanticsLabel('Gravar áudio')),
      );
      await tela.assentar();
      await dedo.up();
      await tela.assentar();

      expect(
        find.text('Libere o microfone para gravar áudio.'),
        findsOneWidget,
      );
    });
  });
}
