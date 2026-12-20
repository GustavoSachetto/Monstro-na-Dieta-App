import '../utils/result.dart';
import 'exceptions.dart';
import 'failures.dart';

abstract final class ErrorMapper {
  static void Function(String categoria, Object erro)? aoCapturar;

  static Failure map(Object erro) => switch (erro) {
    NetworkException(:final message) => NetworkFailure(debugMessage: message),
    ServerException(:final message, :final statusCode) =>
      statusCode == 401 || statusCode == 403
          ? ServerFailure(
              code: FailureCode.unauthorized,
              statusCode: statusCode,
              debugMessage: message,
            )
          : ServerFailure(
              statusCode: statusCode,
              debugMessage: message,
              args: [statusCode],
            ),
    CacheException(:final message) => CacheFailure(debugMessage: message),
    _ => UnexpectedFailure(debugMessage: '$erro'),
  };

  static Future<Result<T>> guard<T>(
    String categoria,
    Future<T> Function() acao,
  ) async {
    try {
      return Success(await acao());
    } catch (erro) {
      if (erro is! ServerException && erro is! NetworkException) {
        aoCapturar?.call(categoria, erro);
      }
      return Error(map(erro));
    }
  }
}
