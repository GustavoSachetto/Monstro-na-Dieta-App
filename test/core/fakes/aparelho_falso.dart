import 'package:monstro_na_dieta/core/log/app_logger.dart';
import 'package:monstro_na_dieta/core/log/data/log_origem_provider.dart';
import 'package:monstro_na_dieta/core/log/entity/evento_log.dart';
import 'package:monstro_na_dieta/core/log/entity/log_repository.dart';
import 'package:monstro_na_dieta/core/log/entity/lote_log.dart';
import 'package:monstro_na_dieta/core/log/entity/nivel_log.dart';
import 'package:monstro_na_dieta/core/log/entity/origem_log.dart';
import 'package:monstro_na_dieta/core/utils/result.dart';
import 'package:monstro_na_dieta/features/abertura/domain/entity/condicoes_aparelho.dart';
import 'package:monstro_na_dieta/features/abertura/domain/repository/aparelho_repository.dart';
import 'package:monstro_na_dieta/features/notificacoes/domain/entity/lembrete.dart';
import 'package:monstro_na_dieta/features/notificacoes/domain/repository/notificador_repository.dart';

/// Notificador que não agenda nada no aparelho.
class NotificadorMudo implements NotificadorRepository {
  @override
  Future<Result<void>> agendar(
    List<Lembrete> lembretes,
    CanalNotificacao canal,
  ) async => const Success(null);

  @override
  Future<Result<void>> cancelar() async => const Success(null);
}

/// Aparelho sempre conectado e em boas condições.
class AparelhoBom implements AparelhoRepository {
  @override
  Future<Result<CondicoesAparelho>> verificar() async =>
      const Success(CondicoesAparelho(temInternet: true));

  @override
  Future<Result<bool>> temInternet() async => const Success(true);

  @override
  Stream<void> get mudancasDeRede => const Stream.empty();
}

/// Logger que não grava nem escreve no console.
AppLogger loggerMudo() =>
    AppLogger(_LogsMudos(), _OrigemMuda())..exibirNoDebug = false;

class _LogsMudos implements LogRepository {
  @override
  Future<void> registrar(EventoLog evento) async {}

  @override
  Future<List<EventoLog>> eventos({
    NivelLog? nivel,
    bool soPendentes = false,
  }) async => const [];

  @override
  Future<List<LoteLog>> montarLotes({
    NivelLog? nivel = NivelLog.erro,
    int limite = 200,
  }) async => const [];

  @override
  Future<void> marcarEnviados(Iterable<String> idsDeEventos) async {}

  @override
  Future<void> limpar({required DateTime antesDe}) async {}
}

class _OrigemMuda implements LogOrigemProvider {
  @override
  Future<void> iniciar() async {}

  @override
  Future<OrigemLog> origem() async => const OrigemLog(
    tipo: 'mobile',
    plataforma: 'teste',
    versao: '0',
    compilacao: '0',
    ambiente: 'desenvolvimento',
    dispositivo: DispositivoLog(sistemaOperacional: '0', modelo: 'teste'),
    rede: RedeLog(tipo: 'wifi', vpnAtiva: false),
  );
}
