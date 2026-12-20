import '../entity/evento_log.dart';
import '../entity/nivel_log.dart';

abstract interface class LogLocalDataSource {
  Future<void> inserir(EventoLog evento);

  Future<List<EventoLog>> listar({
    NivelLog? nivel,
    bool soPendentes = false,
    int? limite,
  });

  Future<void> marcarEnviados(Iterable<String> ids);

  Future<void> removerAntesDe(DateTime data);

  Future<void> manterNoMaximo(int quantidade);
}
