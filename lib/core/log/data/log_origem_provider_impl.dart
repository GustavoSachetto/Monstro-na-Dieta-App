import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:injectable/injectable.dart';

import '../../config/app_config.dart';
import '../entity/origem_log.dart';
import 'log_origem_provider.dart';

@LazySingleton(as: LogOrigemProvider)
class LogOrigemProviderImpl implements LogOrigemProvider {
  OrigemLog? _estatica;

  @override
  Future<void> iniciar() async {
    _estatica ??= await _montar(
      const RedeLog(tipo: 'desconhecida', vpnAtiva: false),
    );
  }

  @override
  Future<OrigemLog> origem() async {
    await iniciar();
    final base = _estatica!;
    return OrigemLog(
      tipo: base.tipo,
      plataforma: base.plataforma,
      versao: base.versao,
      compilacao: base.compilacao,
      ambiente: base.ambiente,
      dispositivo: base.dispositivo,
      rede: await _rede(),
    );
  }

  Future<OrigemLog> _montar(RedeLog rede) async {
    final dispositivo = await _dispositivo();
    return OrigemLog(
      tipo: 'mobile',
      plataforma: kIsWeb ? 'web' : defaultTargetPlatform.name.toLowerCase(),
      versao: AppConfig.versao.isEmpty ? 'desconhecida' : AppConfig.versao,
      compilacao: dotenv.isInitialized
          ? (dotenv.maybeGet('APP_COMPILACAO') ?? '').trim()
          : '',
      ambiente: switch (AppConfig.ambiente) {
        Ambiente.dev => 'desenvolvimento',
        Ambiente.hml => 'homologacao',
        Ambiente.demo => 'demonstracao',
        Ambiente.prd => 'producao',
      },
      dispositivo: dispositivo,
      rede: rede,
    );
  }

  Future<DispositivoLog> _dispositivo() async {
    const desconhecido = DispositivoLog(
      sistemaOperacional: 'desconhecido',
      modelo: 'desconhecido',
    );
    if (kIsWeb) return desconhecido;
    try {
      final info = DeviceInfoPlugin();
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final a = await info.androidInfo;
          return DispositivoLog(
            sistemaOperacional: a.version.release,
            modelo: a.model,
          );
        case TargetPlatform.iOS:
          final i = await info.iosInfo;
          return DispositivoLog(
            sistemaOperacional: i.systemVersion,
            modelo: i.utsname.machine,
          );
        default:
          return desconhecido;
      }
    } catch (_) {
      return desconhecido;
    }
  }

  Future<RedeLog> _rede() async {
    try {
      final tipos = await Connectivity().checkConnectivity();
      final tipo = tipos.firstWhere(
        (t) => t != ConnectivityResult.vpn,
        orElse: () => ConnectivityResult.none,
      );
      return RedeLog(
        tipo: switch (tipo) {
          ConnectivityResult.wifi => 'wifi',
          ConnectivityResult.mobile => 'celular',
          ConnectivityResult.ethernet => 'ethernet',
          ConnectivityResult.none => 'nenhuma',
          _ => 'outra',
        },
        vpnAtiva: tipos.contains(ConnectivityResult.vpn),
      );
    } catch (_) {
      return const RedeLog(tipo: 'desconhecida', vpnAtiva: false);
    }
  }
}
