import 'nivel_log.dart';
import 'requisicao_log.dart';

class ErroLog {
  final String tipo;
  final bool tratado;

  const ErroLog({required this.tipo, required this.tratado});

  Map<String, Object?> toJson() => {'tipo': tipo, 'tratado': tratado};
}

class EventoLog {
  final String id;
  final DateTime dataHora;
  final NivelLog nivel;
  final String categoria;
  final String mensagem;
  final RequisicaoLog? requisicao;
  final Map<String, Object?> atributos;
  final ErroLog? erro;
  final String idSessao;

  const EventoLog({
    required this.id,
    required this.dataHora,
    required this.nivel,
    required this.categoria,
    required this.mensagem,
    required this.idSessao,
    this.requisicao,
    this.atributos = const {},
    this.erro,
  });

  Map<String, Object?> toJson() => {
    'id_evento': id,
    'data_hora': dataHora.toUtc().toIso8601String(),
    'nivel': nivel.name,
    'categoria': categoria,
    'mensagem': mensagem,
    if (requisicao != null) 'requisicao': requisicao!.toJson(),
    'atributos': atributos,
    if (erro != null) 'erro': erro!.toJson(),
  };
}
