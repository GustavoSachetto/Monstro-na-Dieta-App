import 'evento_log.dart';
import 'origem_log.dart';

class LoteLog {
  final String id;
  final DateTime enviadoEm;
  final String idSessao;
  final OrigemLog origem;
  final List<EventoLog> eventos;

  const LoteLog({
    required this.id,
    required this.enviadoEm,
    required this.idSessao,
    required this.origem,
    required this.eventos,
  });

  Map<String, Object?> toJson() => {
    'id_lote': id,
    'enviado_em': '${enviadoEm.toUtc().toIso8601String().split('.').first}Z',
    'id_sessao': idSessao,
    'origem': origem.toJson(),
    'eventos': [for (final e in eventos) e.toJson()],
  };
}
