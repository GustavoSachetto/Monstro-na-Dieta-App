import 'dart:convert';
import 'dart:typed_data';

import '../../domain/entity/acao_proposta.dart';
import '../../domain/entity/audio.dart';
import '../../domain/entity/mensagem_chat.dart';
import '../../domain/entity/resumo_conversa.dart';

class AcaoPropostaModel {
  final int? id;
  final int? mensagemId;
  final String tipo;
  final Map<String, Object?> parametros;
  final String status;
  final String? respondidaEm;
  final List<String> desfazer;

  const AcaoPropostaModel({
    this.id,
    this.mensagemId,
    required this.tipo,
    required this.parametros,
    required this.status,
    this.respondidaEm,
    this.desfazer = const [],
  });

  factory AcaoPropostaModel.fromMap(Map<String, Object?> l) =>
      AcaoPropostaModel(
        id: l['id'] as int,
        mensagemId: l['mensagem_id'] as int,
        tipo: l['tipo'] as String,
        parametros:
            jsonDecode(l['parametros'] as String) as Map<String, Object?>,
        status: l['status'] as String,
        respondidaEm: l['respondida_em'] as String?,
        desfazer: [...jsonDecode(l['desfazer'] as String? ?? '[]') as List]
            .cast<String>(),
      );

  Map<String, Object?> toMap(int mensagemId) => {
    'mensagem_id': mensagemId,
    'tipo': tipo,
    'parametros': jsonEncode(parametros),
    'status': status,
  };

  AcaoProposta toEntity() => AcaoProposta(
    id: id,
    mensagemId: mensagemId,
    tipo: tipo,
    parametros: parametros,
    status: StatusAcao.values.byName(status),
    respondidaEm: DateTime.tryParse(respondidaEm ?? ''),
    desfazer: desfazer,
  );

  factory AcaoPropostaModel.fromEntity(AcaoProposta e) => AcaoPropostaModel(
    id: e.id,
    mensagemId: e.mensagemId,
    tipo: e.tipo,
    parametros: e.parametros,
    status: e.status.name,
    respondidaEm: e.respondidaEm?.toIso8601String(),
    desfazer: e.desfazer,
  );
}

class AudioModel {
  final Uint8List bytes;
  final String mime;

  const AudioModel({required this.bytes, required this.mime});

  AudioGravado toEntity() => AudioGravado(bytes: bytes, mime: mime);

  factory AudioModel.fromEntity(AudioGravado e) =>
      AudioModel(bytes: e.bytes, mime: e.mime);
}

class MensagemChatModel {
  final int? id;
  final int usuarioId;
  final String autor;
  final String tipo;
  final String conteudo;
  final String? audioUrl;
  final List<Uint8List> fotos;
  final int? duracaoSeg;
  final AudioModel? audio;
  final bool temAudio;
  final String criadoEm;
  final AcaoPropostaModel? acao;

  const MensagemChatModel({
    this.id,
    required this.usuarioId,
    required this.autor,
    required this.tipo,
    required this.conteudo,
    this.audioUrl,
    this.fotos = const [],
    this.duracaoSeg,
    this.audio,
    this.temAudio = false,
    required this.criadoEm,
    this.acao,
  });

  factory MensagemChatModel.fromMap(
    Map<String, Object?> l, {
    List<Uint8List> fotos = const [],
    bool temAudio = false,
    AcaoPropostaModel? acao,
  }) => MensagemChatModel(
    id: l['id'] as int,
    usuarioId: l['usuario_id'] as int,
    autor: l['autor'] as String,
    tipo: l['tipo'] as String,
    conteudo: l['conteudo'] as String,
    audioUrl: l['audio_url'] as String?,
    fotos: fotos,
    temAudio: temAudio,
    duracaoSeg: l['duracao_seg'] as int?,
    criadoEm: l['criado_em'] as String,
    acao: acao,
  );

  Map<String, Object?> toMap() => {
    'usuario_id': usuarioId,
    'autor': autor,
    'tipo': tipo,
    'conteudo': conteudo,
    'audio_url': audioUrl,
    'duracao_seg': duracaoSeg,
    'criado_em': criadoEm,
  };

  MensagemChat toEntity() => MensagemChat(
    id: id,
    usuarioId: usuarioId,
    autor: Autor.values.byName(autor),
    tipo: TipoMensagem.values.byName(tipo),
    conteudo: semAnotacoes(conteudo),
    audioUrl: audioUrl,
    fotos: fotos,
    temAudio: temAudio,
    duracaoSeg: duracaoSeg,
    criadoEm: DateTime.parse(criadoEm),
    acao: acao?.toEntity(),
  );

  factory MensagemChatModel.fromEntity(MensagemChat e) => MensagemChatModel(
    id: e.id,
    usuarioId: e.usuarioId,
    autor: e.autor.name,
    tipo: e.tipo.name,
    conteudo: e.conteudo,
    audioUrl: e.audioUrl,
    fotos: e.fotos,
    duracaoSeg: e.duracaoSeg,
    audio: e.audio == null ? null : AudioModel.fromEntity(e.audio!),
    temAudio: e.temAudio,
    criadoEm: e.criadoEm.toIso8601String(),
    acao: e.acao == null ? null : AcaoPropostaModel.fromEntity(e.acao!),
  );
}

class ResumoConversaModel {
  final String texto;
  final int ateMensagemId;

  const ResumoConversaModel({required this.texto, required this.ateMensagemId});

  factory ResumoConversaModel.fromMap(Map<String, Object?> l) =>
      ResumoConversaModel(
        texto: l['texto'] as String,
        ateMensagemId: l['ate_mensagem_id'] as int,
      );

  ResumoConversa toEntity() =>
      ResumoConversa(texto: texto, ateMensagemId: ateMensagemId);

  factory ResumoConversaModel.fromEntity(ResumoConversa e) =>
      ResumoConversaModel(texto: e.texto, ateMensagemId: e.ateMensagemId);
}
