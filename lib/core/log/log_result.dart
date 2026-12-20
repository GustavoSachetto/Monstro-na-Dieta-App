import '../error/failures.dart';
import '../utils/result.dart';
import 'app_logger.dart';

extension LogResult<T> on Future<Result<T>> {
  Future<Result<T>> registrar(
    AppLogger log,
    String categoria,
    String acao, {
    Map<String, Object?> atributos = const {},
    bool soFalhas = false,
  }) async {
    final resultado = await this;
    switch (resultado) {
      case Success():
        if (!soFalhas) {
          await log.sucesso(
            categoria,
            '${acao}_concluida',
            atributos: atributos,
          );
        }
      case Error(:final failure):
        await log.erro(
          categoria,
          '${acao}_falhou',
          erro: failure,
          atributos: {
            ...atributos,
            'codigo': failure.code.name,
            if (failure.debugMessage != null) 'detalhe': failure.debugMessage,
          },
        );
    }
    return resultado;
  }
}

extension LogFailure on Failure {
  Map<String, Object?> get atributosDeLog => {'codigo': code.name};
}
