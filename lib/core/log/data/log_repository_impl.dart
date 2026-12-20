import 'package:injectable/injectable.dart';

import '../entity/evento_log.dart';
import '../entity/gerador_de_ids.dart';
import '../entity/log_repository.dart';
import '../entity/lote_log.dart';
import '../entity/nivel_log.dart';
import 'log_local_datasource.dart';
import 'log_origem_provider.dart';

@LazySingleton(as: LogRepository)
class LogRepositoryImpl implements LogRepository {
  final LogLocalDataSource _local;
  final LogOrigemProvider _origem;

  LogRepositoryImpl(this._local, this._origem);

  static const _maximoGuardado = 2000;

  @override
  Future<void> registrar(EventoLog evento) async {
    await _local.inserir(evento);
    await _local.manterNoMaximo(_maximoGuardado);
  }

  @override
  Future<List<EventoLog>> eventos({
    NivelLog? nivel,
    bool soPendentes = false,
  }) => _local.listar(nivel: nivel, soPendentes: soPendentes);

  @override
  Future<List<LoteLog>> montarLotes({
    NivelLog? nivel = NivelLog.erro,
    int limite = 200,
  }) async {
    final pendentes = await _local.listar(
      nivel: nivel,
      soPendentes: true,
      limite: limite,
    );
    if (pendentes.isEmpty) return const [];
    final origem = await _origem.origem();
    final porSessao = <String, List<EventoLog>>{};
    for (final e in pendentes) {
      porSessao.putIfAbsent(e.idSessao, () => []).add(e);
    }
    final agora = DateTime.now().toUtc();
    return [
      for (final eventos in porSessao.values)
        LoteLog(
          id: GeradorDeIds.lote(),
          enviadoEm: agora,
          idSessao: eventos.first.idSessao,
          origem: origem,
          eventos: eventos,
        ),
    ];
  }

  @override
  Future<void> marcarEnviados(Iterable<String> idsDeEventos) =>
      _local.marcarEnviados(idsDeEventos);

  @override
  Future<void> limpar({required DateTime antesDe}) =>
      _local.removerAntesDe(antesDe);
}
