import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';

@injectable
class ValidarEmailUseCase {
  const ValidarEmailUseCase();

  Result<void> call(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim())
      ? const Success(null)
      : const Error(ValidationFailure(FailureCode.emailInvalido));
}
