import 'dart:typed_data';

import '../../../../core/error/failures.dart';
import '../entity/audio.dart';

/// Um passo da conversa no formato do provedor; o domínio não o interpreta.
typedef Passo = Map<String, Object?>;

class ChamadaFerramenta {
  const ChamadaFerramenta({
    required this.id,
    required this.nome,
    this.argumentos = const {},
  });

  final String id;
  final String nome;
  final Map<String, Object?> argumentos;
}

class RespostaModelo {
  const RespostaModelo({
    required this.passos,
    this.texto = '',
    this.chamadas = const [],
  });

  /// Devolvidos ao modelo exatamente como vieram, na rodada seguinte.
  final List<Passo> passos;
  final String texto;
  final List<ChamadaFerramenta> chamadas;
}

/// Falha do modelo; a tela escolhe o texto pelo código.
class ErroIa implements Exception {
  const ErroIa(this.failure, {this.indisponivel = false});
  final Failure failure;

  /// O modelo está fora ou lotado: vale tentar outro.
  final bool indisponivel;

  @override
  String toString() => 'ErroIa(${failure.code.name})';
}

/// O que o agente precisa de um modelo de linguagem.
abstract interface class ModeloIa {
  bool get configurado;

  /// Volta ao modelo principal, no começo de cada pergunta.
  void usarPrincipal();

  /// Passa ao próximo modelo; `false` se não houver mais.
  bool usarReserva();

  Passo passoUsuario(
    String texto, {
    List<Uint8List> imagens,
    List<AudioGravado> audios,
  });
  Passo passoAssistente(String texto);
  Passo passoResultado(
    ChamadaFerramenta chamada,
    Object? resultado, {
    bool erro = false,
  });

  Future<RespostaModelo> gerar({
    required String instrucao,
    required List<Passo> entrada,
    required List<Map<String, Object?>> ferramentas,
  });
}
