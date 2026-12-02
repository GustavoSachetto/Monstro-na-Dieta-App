import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/config/ia_config.dart';
import '../../../core/domain/usuario_local.dart';
import '../domain/acao_proposta.dart';
import '../domain/agente.dart';
import '../domain/assistente_repository.dart';
import '../domain/audio.dart';
import '../domain/ferramenta.dart';
import '../domain/mensagem_chat.dart';
import '../domain/modelo_ia.dart';
import '../domain/prompts.dart';
import '../domain/resumo_conversa.dart';
import '../../../core/l10n/l10n.dart';

enum PoseTonhao { normal, pensa, flex }

class AssistenteController extends ChangeNotifier {
  AssistenteController(this._repo, this._agente, {required this.aoAlterar});

  final AssistenteRepository _repo;
  final Agente _agente;

  /// Recarrega o app depois que uma proposta é aplicada.
  final Future<void> Function() aoAlterar;

  List<MensagemChat> mensagens = const [];
  bool digitando = false;

  /// Termina quando a resposta em andamento chega.
  Completer<void>? _resposta;
  bool _comemorando = false;
  bool _aplicando = false;
  bool _alterou = false;
  Timer? _fimDaFesta;

  /// O chat cobre a aba atual, mantendo o menu.
  bool aberto = false;

  PoseTonhao get pose => digitando
      ? PoseTonhao.pensa
      : (_comemorando ? PoseTonhao.flex : PoseTonhao.normal);

  /// Verdadeiro uma vez se os dados mudaram, para a tela de baixo se refazer.
  bool consumirAlteracao() {
    final houve = _alterou;
    _alterou = false;
    return houve;
  }

  Future<void> carregar() async {
    mensagens = await _repo.mensagens();
    notifyListeners();
  }

  void abrir() {
    aberto = true;
    notifyListeners();
  }

  void fechar() {
    if (!aberto) return;
    aberto = false;
    notifyListeners();
  }

  Future<void> _dizer(
    Autor autor,
    String texto, {
    TipoMensagem tipo = TipoMensagem.texto,
    int? duracao,
    AcaoProposta? acao,
    List<Uint8List> fotos = const [],
    AudioGravado? audio,
  }) async {
    await _repo.adicionar(
      MensagemChat(
        usuarioId: usuarioLocal,
        autor: autor,
        tipo: tipo,
        conteudo: texto,
        duracaoSeg: duracao,
        fotos: fotos,
        audio: audio,
        criadoEm: DateTime.now(),
        acao: acao,
      ),
    );
    await carregar();
  }

  Future<void> enviar(String texto, {List<Uint8List> fotos = const []}) async {
    final limpo = texto.trim();
    if ((limpo.isEmpty && fotos.isEmpty) || digitando) return;
    await _perguntar(
      () => _dizer(
        Autor.usuario,
        limpo,
        tipo: fotos.isEmpty ? TipoMensagem.texto : TipoMensagem.foto,
        fotos: fotos,
      ),
    );
  }

  Future<void> enviarAudio(AudioGravado audio, int segundos) async {
    // gravado enquanto o Tonhão respondia: espera a vez, sem perder o áudio
    while (_resposta != null) {
      await _resposta!.future;
    }
    await _perguntar(
      () => _dizer(
        Autor.usuario,
        '',
        tipo: TipoMensagem.audio,
        duracao: segundos,
        audio: audio,
      ),
    );
  }

  /// Grava a mensagem do usuário e busca a resposta.
  Future<void> _perguntar(Future<void> Function() gravar) async {
    digitando = true;
    final fim = _resposta = Completer<void>();
    try {
      await gravar();
      if (!_agente.configurado) {
        await _dizer(Autor.assistente, Prompts.semChave);
        return;
      }
      final resumos = await _memoria();
      final r = await _agente.conversar(
        mensagens,
        resumos: resumos,
        audios: await _audiosRecentes(),
      );
      await _dizer(Autor.assistente, r.texto, acao: r.proposta);
    } on ErroIa catch (e) {
      await _dizer(Autor.assistente, e.mensagem);
    } catch (erro, pilha) {
      debugPrint('Falha no assistente: $erro\n$pilha');
      await _dizer(Autor.assistente, Prompts.falhaDoServico);
    } finally {
      digitando = false;
      _resposta = null;
      fim.complete();
      notifyListeners();
    }
  }

  /// Os áudios que seguem ao modelo, por id da mensagem: os mais novos, até o
  /// limite de quantidade e de tamanho do pedido.
  Future<Map<int, AudioGravado>> _audiosRecentes() async {
    final recentes = mensagens.reversed
        .take(IaConfig.mensagensDeContexto)
        .where((m) => m.temAudio)
        .take(IaConfig.audiosNoContexto);
    final audios = <int, AudioGravado>{};
    var bytes = 0;
    for (final m in recentes.toList()) {
      final audio = await _repo.audio(m.id!);
      if (audio == null) continue;
      bytes += audio.bytes.length;
      if (bytes > IaConfig.bytesDeAudioNoContexto) break;
      audios[m.id!] = audio;
    }
    return audios;
  }

  /// Resume o que já não cabe no contexto e devolve os resumos guardados.
  Future<List<ResumoConversa>> _memoria() async {
    final resumos = await _repo.resumos();
    final ate = resumos.isEmpty ? 0 : resumos.last.ateMensagemId;
    final bloco = blocoAResumir([
      for (final m in mensagens)
        if (m.id! > ate) m,
    ]);
    if (bloco.isEmpty) return resumos;
    try {
      final texto = await _agente.resumir(bloco);
      await _repo.salvarResumo(
        ResumoConversa(texto: texto, ateMensagemId: bloco.last.id!),
      );
    } catch (erro) {
      // sem resumo agora, a pergunta segue; tenta de novo na próxima
      debugPrint('Falha ao resumir: $erro');
      return resumos;
    }
    return _repo.resumos();
  }

  Future<void> responderAcao(AcaoProposta acao, StatusAcao status) async {
    if (_aplicando) return; // toque duplo não aplica duas vezes
    _aplicando = true;
    try {
      if (status != StatusAcao.aplicada) {
        await _repo.responderAcao(acao.id!, status);
        await carregar();
        return;
      }
      final List<String> registro;
      try {
        registro = await _agente.aplicar(acao);
      } catch (erro) {
        await _repo.responderAcao(acao.id!, StatusAcao.falhou);
        await _dizer(
          Autor.assistente,
          erro is ErroFerramenta ? erro.mensagem : textos.naoAplicouMudanca,
        );
        return;
      }
      await _repo.responderAcao(
        acao.id!,
        StatusAcao.aplicada,
        desfazer: registro,
      );
      _alterou = true;
      _comemorando = true;
      _fimDaFesta?.cancel();
      _fimDaFesta = Timer(const Duration(milliseconds: 2500), () {
        _comemorando = false;
        notifyListeners();
      });
      await aoAlterar();
      await carregar();
    } finally {
      _aplicando = false;
    }
  }

  /// Só a aplicação mais recente pode voltar: desfazer uma antiga por cima de
  /// outras mais novas embaralharia os dados.
  bool podeDesfazer(AcaoProposta acao) {
    if (acao.status != StatusAcao.aplicada || acao.desfazer.isEmpty) {
      return false;
    }
    return !mensagens.any((m) {
      final outra = m.acao;
      return outra != null &&
          outra.status == StatusAcao.aplicada &&
          outra.id != acao.id &&
          (outra.respondidaEm?.isAfter(acao.respondidaEm!) ?? false);
    });
  }

  Future<void> desfazerAcao(AcaoProposta acao) async {
    if (_aplicando || !podeDesfazer(acao)) return;
    _aplicando = true;
    try {
      try {
        await _agente.desfazer(acao);
      } catch (erro) {
        debugPrint('Falha ao desfazer: $erro');
        await _dizer(Autor.assistente, Prompts.naoDesfez);
        return;
      }
      await _repo.responderAcao(acao.id!, StatusAcao.desfeita);
      _alterou = true;
      _comemorando = false;
      await aoAlterar();
      await _dizer(Autor.assistente, Prompts.desfeito);
    } finally {
      _aplicando = false;
    }
  }

  @override
  void dispose() {
    _fimDaFesta?.cancel();
    super.dispose();
  }
}
