import '../error/error_mapper.dart';
import '../error/failures.dart';

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

final class Error<T> extends Result<T> {
  final Failure failure;
  const Error(this.failure);
}

extension ResultX<T> on Result<T> {
  T? get dataOrNull => switch (this) {
    Success(:final data) => data,
    Error() => null,
  };

  Failure? get failureOrNull => switch (this) {
    Success() => null,
    Error(:final failure) => failure,
  };

  bool get isSuccess => this is Success<T>;

  R fold<R>(
    R Function(Failure failure) onError,
    R Function(T data) onSuccess,
  ) => switch (this) {
    Success(:final data) => onSuccess(data),
    Error(:final failure) => onError(failure),
  };
}

class FailureException implements Exception {
  final Failure failure;
  const FailureException(this.failure);
}

extension ResultUnwrap<T> on Result<T> {
  T get unwrap => switch (this) {
    Success(:final data) => data,
    Error(:final failure) => throw FailureException(failure),
  };
}

Future<Result<T>> attempt<T>(Future<T> Function() body) async {
  try {
    return Success(await body());
  } on FailureException catch (e) {
    return Error(e.failure);
  } catch (e) {
    return Error(ErrorMapper.map(e));
  }
}
