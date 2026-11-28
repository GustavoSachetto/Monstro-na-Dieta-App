import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../domain/condicoes_aparelho.dart';

class VerificadorDoAparelho implements VerificadorAparelho {
  /// Endereço que só responde "204, sem conteúdo": serve para testar a rede
  /// sem enviar nada do usuário.
  static final _teste = Uri.parse('https://www.gstatic.com/generate_204');

  @override
  Future<bool> temInternet() async {
    // na web, a página já veio pela rede (e o navegador barraria o teste)
    if (kIsWeb) return true;
    try {
      final r = await http.get(_teste).timeout(const Duration(seconds: 6));
      return r.statusCode < 400;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<void> get mudancasDeRede => Connectivity().onConnectivityChanged;

  /// RAM total (MB) e espaço livre (MB), só no Android e no iOS.
  Future<(int?, int?)> _memoria() async {
    if (kIsWeb) return (null, null);
    try {
      final info = DeviceInfoPlugin();
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final a = await info.androidInfo;
          return (a.physicalRamSize, a.freeDiskSize ~/ (1024 * 1024));
        case TargetPlatform.iOS:
          final i = await info.iosInfo;
          return (i.physicalRamSize, i.freeDiskSize ~/ (1024 * 1024));
        default:
          return (null, null);
      }
    } catch (erro) {
      debugPrint('Não consegui ler o aparelho: $erro');
      return (null, null);
    }
  }

  @override
  Future<CondicoesAparelho> verificar() async {
    final (ram, livre) = await _memoria();
    return CondicoesAparelho(
      ramMb: ram,
      livreMb: livre,
      temInternet: await temInternet(),
    );
  }
}
