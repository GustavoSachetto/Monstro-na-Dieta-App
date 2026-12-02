import 'dart:convert';

import '../../../core/config/ia_config.dart';
import '../../../core/domain/diario_alteracoes.dart';
import '../../../core/utils/datas.dart';
import 'acao_proposta.dart';
import 'audio.dart';
import 'ferramenta.dart';
import 'mensagem_chat.dart';
import 'modelo_ia.dart';
import 'prompts.dart';
import 'resumo_conversa.dart';
import '../../../core/l10n/l10n.dart';

class RespostaAgente {
  const RespostaAgente(this.texto, [this.proposta]);
  final String texto;

  /// Todas as mudanças pedidas na resposta, para confirmar de uma vez.
  final AcaoProposta? proposta;
}

/// Laço do agente: o modelo pede ferramentas, o app executa e devolve os
/// resultados, até vir a resposta em texto. Escritas viram propostas.
class Agente {
  Agente(this._modelo, List<Ferramenta> ferramentas, [this._diario])
    : _ferramentas = {for (final f in ferramentas) f.nome: f};

  final ModeloIa _modelo;
  final DiarioAlteracoes? _diario;
  final Map<String, Ferramenta> _ferramentas;

  bool get configurado => _modelo.configurado;

  Iterable<Ferramenta> get ferramentas => _ferramentas.values;

  /// A conversa anterior vai como contexto, com a situação das propostas.
  List<Passo> _contexto(
    List<MensagemChat> mensagens,
    Map<int, AudioGravado> audios,
  ) {
    final recentes = mensagens.length > IaConfig.mensagensDeContexto
        ? mensagens.sublist(mensagens.length - IaConfig.mensagensDeContexto)
        : mensagens;
    // imagens pesam: vão as mais recentes, até o limite
    final enviar = <MensagemChat>{};
    var total = 0;
    for (final m in recentes.reversed.where((m) => m.fotos.isNotEmpty)) {
      if (total + m.fotos.length > IaConfig.fotosNoContexto) break;
      total += m.fotos.length;
      enviar.add(m);
    }

    final passos = <Passo>[];
    var comecou = false;
    for (final m in recentes) {
      final doUsuario = m.autor == Autor.usuario;
      comecou = comecou || doUsuario;
      if (!comecou) continue; // a conversa precisa começar pelo usuário
      final audio = audios[m.id];
      var conteudo = switch (m.tipo) {
        TipoMensagem.audio =>
          audio == null ? Prompts.audioAntigo : Prompts.audioAnexado,
        TipoMensagem.foto when m.conteudo.isEmpty => Prompts.fotoSemLegenda,
        _ => m.conteudo,
      };
      if (m.fotos.isNotEmpty && !enviar.contains(m)) {
        conteudo = '$conteudo ${Prompts.fotoAntiga}';
      }
      passos.add(
        doUsuario
            ? _modelo.passoUsuario(
                conteudo,
                imagens: enviar.contains(m) ? m.fotos : const [],
                audios: [?audio],
              )
            : _modelo.passoAssistente(conteudo),
      );
    }
    return passos;
  }

  /// A última mensagem da lista é a pergunta do usuário. Se o modelo estiver
  /// indisponível, a pergunta recomeça no próximo: recomeçar é seguro, porque
  /// nada é gravado antes da confirmação.
  Future<RespostaAgente> conversar(
    List<MensagemChat> mensagens, {
    List<ResumoConversa> resumos = const [],
    Map<int, AudioGravado> audios = const {},
  }) => _comReserva(() => _conversar(mensagens, resumos, audios));

  /// Condensa um trecho antigo da conversa. Só o texto segue; imagens não.
  Future<String> resumir(List<MensagemChat> trecho) async {
    final inicio = trecho.length - IaConfig.mensagensPorResumo;
    final linhas = [
      for (final m in trecho.skip(inicio < 0 ? 0 : inicio))
        [
          m.autor == Autor.usuario ? 'Usuário:' : 'Tonhão:',
          m.conteudo,
          if (m.fotos.isNotEmpty) '(com foto)',
          if (m.tipo == TipoMensagem.audio) '(mensagem de voz)',
          if (m.acao case final a?)
            '(proposta: ${a.titulo} — ${a.detalhe}: ${a.status.name})',
        ].join(' '),
    ];
    final resposta = await _comReserva(
      () => _modelo.gerar(
        instrucao: Prompts.resumir,
        entrada: [_modelo.passoUsuario(linhas.join('\n'))],
        ferramentas: const [],
      ),
    );
    final texto = semAnotacoes(resposta.texto);
    if (texto.isEmpty) throw ErroIa(Prompts.semResposta);
    return texto;
  }

  Future<T> _comReserva<T>(Future<T> Function() pedido) async {
    _modelo.usarPrincipal();
    while (true) {
      try {
        return await pedido();
      } on ErroIa catch (e) {
        if (!e.indisponivel || !_modelo.usarReserva()) rethrow;
      }
    }
  }

  Future<RespostaAgente> _conversar(
    List<MensagemChat> mensagens,
    List<ResumoConversa> resumos,
    Map<int, AudioGravado> audios,
  ) async {
    // o que já foi resumido não segue de novo na íntegra
    final ate = resumos.isEmpty ? 0 : resumos.last.ateMensagemId;
    final entrada = _contexto([
      for (final m in mensagens)
        if ((m.id ?? 0) > ate) m,
    ], audios);
    // a situação das propostas vai aqui, e não no histórico: no meio das
    // falas, o modelo copiava a anotação para a resposta
    final propostasAnteriores = [
      for (final m in mensagens)
        if (m.acao case final a?)
          '${a.titulo} — ${a.detalhe}: ${a.status.name}',
    ];
    final instrucao = [
      Prompts.sistema,
      Prompts.contexto(porExtenso(chaveHoje())),
      if (resumos.isNotEmpty)
        Prompts.memoria([for (final r in resumos) r.texto]),
      if (propostasAnteriores.isNotEmpty)
        Prompts.situacaoDasPropostas(
          propostasAnteriores.reversed.take(5).toList().reversed,
        ),
    ].join('\n');
    final declaracoes = [for (final f in _ferramentas.values) f.declaracao];
    final propostas = <String, ItemProposta>{};
    RespostaAgente responder(String texto) => RespostaAgente(
      texto,
      propostas.isEmpty ? null : AcaoProposta.de(propostas.values.toList()),
    );

    for (var rodada = 0; rodada < IaConfig.maximoDeRodadas; rodada++) {
      final resposta = await _modelo.gerar(
        instrucao: instrucao,
        entrada: entrada,
        ferramentas: declaracoes,
      );
      entrada.addAll(resposta.passos);

      if (resposta.chamadas.isEmpty) {
        final texto = semAnotacoes(resposta.texto);
        return responder(
          texto.isNotEmpty
              ? texto
              : (propostas.isEmpty ? Prompts.semResposta : Prompts.preparei),
        );
      }
      for (final chamada in resposta.chamadas) {
        try {
          final resultado = await _executar(chamada, propostas);
          entrada.add(_modelo.passoResultado(chamada, resultado));
        } on ErroFerramenta catch (e) {
          entrada.add(
            _modelo.passoResultado(chamada, {'erro': e.mensagem}, erro: true),
          );
        } catch (_) {
          entrada.add(
            _modelo.passoResultado(chamada, {
              'erro': 'A ferramenta falhou. Confira os argumentos.',
            }, erro: true),
          );
        }
      }
    }
    return responder(
      propostas.isEmpty ? Prompts.semResposta : Prompts.preparei,
    );
  }

  Future<Object?> _executar(
    ChamadaFerramenta chamada,
    Map<String, ItemProposta> propostas,
  ) async {
    switch (_ferramentas[chamada.nome]) {
      case FerramentaConsulta f:
        return f.consultar(chamada.argumentos);
      case FerramentaEscrita f:
        final mudanca = await f.preparar(chamada.argumentos);
        // a mesma chamada repetida não vira duas propostas
        propostas['${f.nome}${jsonEncode(chamada.argumentos)}'] = ItemProposta(
          tipo: f.nome,
          titulo: mudanca.titulo,
          detalhe: mudanca.detalhe,
          argumentos: chamada.argumentos,
        );
        return {
          'situacao': Prompts.aguardandoConfirmacao,
          'proposta': '${mudanca.titulo}: ${mudanca.detalhe}',
        };
      case null:
        throw ErroFerramenta('Ferramenta desconhecida: ${chamada.nome}.');
    }
  }

  /// Aplica todas as mudanças confirmadas, na ordem, validando cada uma contra
  /// o estado atual. Se uma falhar, nenhuma fica. Devolve como voltar atrás.
  Future<List<String>> aplicar(AcaoProposta acao) async {
    Future<void> tudo() async {
      for (final item in acao.itens) {
        final ferramenta = _ferramentas[item.tipo];
        if (ferramenta is! FerramentaEscrita) {
          throw ErroFerramenta(textos.propostaAntiga);
        }
        final mudanca = await ferramenta.preparar(item.argumentos);
        await mudanca.aplicar();
      }
    }

    final diario = _diario;
    if (diario != null) return diario.gravar(tudo);
    await tudo();
    return const [];
  }

  Future<void> desfazer(AcaoProposta acao) async {
    if (_diario == null || acao.desfazer.isEmpty) {
      throw ErroFerramenta(textos.naoPodeDesfazer);
    }
    await _diario.desfazer(acao.desfazer);
  }
}
