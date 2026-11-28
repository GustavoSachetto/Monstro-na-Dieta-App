import 'dart:typed_data';

import 'acao_proposta.dart';

enum Autor { usuario, assistente }

enum TipoMensagem { texto, audio, foto }

class MensagemChat {
  const MensagemChat({
    this.id,
    required this.usuarioId,
    required this.autor,
    this.tipo = TipoMensagem.texto,
    required this.conteudo,
    this.audioUrl,
    this.fotos = const [],
    this.duracaoSeg,
    required this.criadoEm,
    this.acao,
  });

  final int? id;
  final int usuarioId;
  final Autor autor;
  final TipoMensagem tipo;
  final String conteudo;
  final String? audioUrl;

  /// Imagens enviadas (`tipo` foto), da tabela `mensagem_foto`.
  final List<Uint8List> fotos;
  final int? duracaoSeg;
  final DateTime criadoEm;
  final AcaoProposta? acao;
}
