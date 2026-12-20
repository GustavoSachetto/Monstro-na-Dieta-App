import 'evento_log.dart';
import 'lote_log.dart';
import 'nivel_log.dart';

abstract interface class LogRepository {
  Future<void> registrar(EventoLog evento);

  Future<List<EventoLog>> eventos({NivelLog? nivel, bool soPendentes = false});

  Future<List<LoteLog>> montarLotes({
    NivelLog? nivel = NivelLog.erro,
    int limite = 200,
  });

  Future<void> marcarEnviados(Iterable<String> idsDeEventos);

  Future<void> limpar({required DateTime antesDe});
}
