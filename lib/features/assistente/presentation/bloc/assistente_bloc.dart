import '../../../../core/log/log_result.dart';
import '../../../../core/log/app_logger.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/consts/app_consts.dart';
import '../../../../core/consts/ia_consts.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/ui/l10n/failure_l10n.dart';
import '../../../../core/ui/l10n/formatadores.dart';
import '../../../../core/ui/l10n/l10n.dart';
import '../../../../core/utils/datas.dart';
import '../../../../core/utils/result.dart';
import '../../../alimentos/presentation/bloc/alimentos_bloc.dart';
import '../../../dieta/presentation/bloc/dieta_bloc.dart';
import '../../../refeicoes/presentation/bloc/refeicoes_bloc.dart';
import '../../../treino/presentation/bloc/treino_bloc.dart';
import '../../../utensilios/presentation/bloc/utensilios_bloc.dart';
import '../../domain/entity/acao_proposta.dart';
import '../../domain/entity/audio.dart';
import '../../domain/entity/mensagem_chat.dart';
import '../../domain/entity/resumo_conversa.dart';
import '../../domain/usecase/adicionar_mensagem_usecase.dart';
import '../../domain/usecase/aplicar_acao_usecase.dart';
import '../../domain/usecase/conversar_usecase.dart';
import '../../domain/usecase/desfazer_acao_usecase.dart';
import '../../domain/usecase/listar_mensagens_usecase.dart';
import '../../domain/usecase/listar_resumos_usecase.dart';
import '../../domain/usecase/obter_audio_usecase.dart';
import '../../domain/usecase/resumir_conversa_usecase.dart';
import '../../domain/usecase/responder_acao_usecase.dart';
import '../../domain/usecase/salvar_resumo_usecase.dart';

enum PoseTonhao { normal, pensa, flex }

class AssistenteState {
  final List<MensagemChat> mensagens;
  final bool digitando;
  final bool aberto;
  final bool comemorando;

  const AssistenteState({
    this.mensagens = const [],
    this.digitando = false,
    this.aberto = false,
    this.comemorando = false,
  });

  AssistenteState copiar({
    List<MensagemChat>? mensagens,
    bool? digitando,
    bool? aberto,
    bool? comemorando,
  }) => AssistenteState(
    mensagens: mensagens ?? this.mensagens,
    digitando: digitando ?? this.digitando,
    aberto: aberto ?? this.aberto,
    comemorando: comemorando ?? this.comemorando,
  );
}

@lazySingleton
class AssistenteBloc extends Cubit<AssistenteState> {
  final AppLogger _log;
  final ListarMensagensUseCase _listarMensagens;
  final AdicionarMensagemUseCase _adicionarMensagem;
  final ObterAudioUseCase _obterAudio;
  final ListarResumosUseCase _listarResumos;
  final SalvarResumoUseCase _salvarResumo;
  final ResponderAcaoUseCase _responderAcao;
  final ConversarUseCase _conversar;
  final ResumirConversaUseCase _resumir;
  final AplicarAcaoUseCase _aplicar;
  final DesfazerAcaoUseCase _desfazer;
  final DietaBloc _dieta;
  final AlimentosBloc _alimentos;
  final UtensiliosBloc _utensilios;
  final RefeicoesBloc _refeicoes;
  final TreinoBloc _treino;

  AssistenteBloc(
    this._log,
    this._listarMensagens,
    this._adicionarMensagem,
    this._obterAudio,
    this._listarResumos,
    this._salvarResumo,
    this._responderAcao,
    this._conversar,
    this._resumir,
    this._aplicar,
    this._desfazer,
    this._dieta,
    this._alimentos,
    this._utensilios,
    this._refeicoes,
    this._treino,
  ) : super(const AssistenteState());

  Completer<void>? _resposta;
  bool _aplicando = false;
  bool _alterou = false;
  Timer? _fimDaFesta;

  List<MensagemChat> get mensagens => state.mensagens;

  bool get digitando => state.digitando;

  bool get aberto => state.aberto;

  PoseTonhao get pose => state.digitando
      ? PoseTonhao.pensa
      : (state.comemorando ? PoseTonhao.flex : PoseTonhao.normal);

  bool consumirAlteracao() {
    final houve = _alterou;
    _alterou = false;
    return houve;
  }

  Future<void> carregar() async {
    final lidas =
        (await _listarMensagens().registrar(
          _log,
          'assistente',
          'listar_mensagens',
          soFalhas: true,
        )).dataOrNull ??
        state.mensagens;
    emit(state.copiar(mensagens: lidas));
  }

  void abrir() => emit(state.copiar(aberto: true));

  void fechar() {
    if (!state.aberto) return;
    emit(state.copiar(aberto: false));
  }

  Future<void> recarregarDados() async {
    await _dieta.carregar();
    await _alimentos.carregar();
    await _utensilios.carregar();
    await _refeicoes.carregar();
    await _treino.carregar();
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
    await _adicionarMensagem(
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
    if ((limpo.isEmpty && fotos.isEmpty) || state.digitando) return;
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

  Future<void> _perguntar(Future<void> Function() gravar) async {
    emit(state.copiar(digitando: true));
    final fim = _resposta = Completer<void>();
    try {
      await gravar();
      if (!_conversar.configurado) {
        await _dizer(Autor.assistente, textos.tonhaoSemChave);
        return;
      }
      final resumos = await _memoria();
      final resultado = await _conversar(
        state.mensagens,
        resumos: resumos,
        audios: await _audiosRecentes(),
        idioma: textos.localeName,
        hoje: porExtenso(chaveHoje()),
      ).registrar(_log, 'assistente', 'conversar');
      switch (resultado) {
        case Success(:final data):
          await _dizer(Autor.assistente, data.texto, acao: data.proposta);
        case Error(:final failure):
          await _dizer(Autor.assistente, failure.localizada);
      }
    } catch (erro, pilha) {
      debugPrint('Falha no assistente: $erro\n$pilha');
      await _log.erro(
        'assistente',
        'falha_inesperada_ao_conversar',
        erro: erro,
      );
      await _dizer(Autor.assistente, textos.tonhaoFalha);
    } finally {
      _resposta = null;
      fim.complete();
      emit(state.copiar(digitando: false));
    }
  }

  Future<Map<int, AudioGravado>> _audiosRecentes() async {
    final recentes = state.mensagens.reversed
        .take(IaConsts.mensagensDeContexto)
        .where((m) => m.temAudio)
        .take(IaConsts.audiosNoContexto);
    final audios = <int, AudioGravado>{};
    var bytes = 0;
    for (final m in recentes.toList()) {
      final audio = (await _obterAudio(m.id!)).dataOrNull;
      if (audio == null) continue;
      bytes += audio.bytes.length;
      if (bytes > IaConsts.bytesDeAudioNoContexto) break;
      audios[m.id!] = audio;
    }
    return audios;
  }

  Future<List<ResumoConversa>> _memoria() async {
    final resumos = (await _listarResumos()).dataOrNull ?? const [];
    final ate = resumos.isEmpty ? 0 : resumos.last.ateMensagemId;
    final bloco = blocoAResumir([
      for (final m in state.mensagens)
        if (m.id! > ate) m,
    ]);
    if (bloco.isEmpty) return resumos;
    final texto = await _resumir(
      bloco,
      idioma: textos.localeName,
    ).registrar(_log, 'assistente', 'resumir_conversa');
    if (texto case Success(:final data)) {
      await _salvarResumo(
        ResumoConversa(texto: data, ateMensagemId: bloco.last.id!),
      );
    } else {
      debugPrint('Falha ao resumir: ${texto.failureOrNull?.code.name}');
      return resumos;
    }
    return (await _listarResumos()).dataOrNull ?? resumos;
  }

  Future<void> responderAcao(AcaoProposta acao, StatusAcao status) async {
    if (_aplicando) return;
    _aplicando = true;
    try {
      if (status != StatusAcao.aplicada) {
        await _responderAcao(acao.id!, status);
        await carregar();
        return;
      }
      final aplicada = await _aplicar(acao)
          .registrar(_log, 'assistente', 'aplicar_proposta');
      if (aplicada case Error(:final failure)) {
        await _responderAcao(acao.id!, StatusAcao.falhou);
        await _dizer(
          Autor.assistente,
          failure is ValidationFailure
              ? failure.localizada
              : textos.naoAplicouMudanca,
        );
        return;
      }
      await _responderAcao(
        acao.id!,
        StatusAcao.aplicada,
        desfazer: aplicada.dataOrNull,
      );
      _alterou = true;
      emit(state.copiar(comemorando: true));
      _fimDaFesta?.cancel();
      _fimDaFesta = Timer(const Duration(milliseconds: 2500), () {
        if (!isClosed) emit(state.copiar(comemorando: false));
      });
      await recarregarDados();
      await carregar();
    } finally {
      _aplicando = false;
    }
  }

  bool podeDesfazer(AcaoProposta acao) {
    if (acao.status != StatusAcao.aplicada || acao.desfazer.isEmpty) {
      return false;
    }
    return !state.mensagens.any((m) {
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
      final resultado = await _desfazer(acao)
          .registrar(_log, 'assistente', 'desfazer_proposta');
      if (resultado is Error) {
        await _dizer(Autor.assistente, textos.tonhaoNaoDesfez);
        return;
      }
      await _responderAcao(acao.id!, StatusAcao.desfeita);
      _alterou = true;
      emit(state.copiar(comemorando: false));
      await recarregarDados();
      await _dizer(Autor.assistente, textos.tonhaoDesfeito);
    } finally {
      _aplicando = false;
    }
  }

  @override
  Future<void> close() {
    _fimDaFesta?.cancel();
    return super.close();
  }
}
