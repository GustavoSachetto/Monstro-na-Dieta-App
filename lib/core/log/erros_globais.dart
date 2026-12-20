import 'package:flutter/foundation.dart';

import 'app_logger.dart';

void registrarErrosGlobais(AppLogger log) {
  final anterior = FlutterError.onError;
  FlutterError.onError = (detalhes) {
    log.erro(
      'sistema',
      'erro_de_framework',
      erro: detalhes.exception,
      tratado: false,
      atributos: {'biblioteca': detalhes.library ?? ''},
    );
    anterior?.call(detalhes);
  };
  PlatformDispatcher.instance.onError = (erro, pilha) {
    log.erro('sistema', 'excecao_nao_tratada', erro: erro, tratado: false);
    return false;
  };
}
