import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';

@injectable
class ValidarSenhaUseCase {
  const ValidarSenhaUseCase();

  Result<void> call(String senha) => senha.length >= 4
      ? const Success(null)
      : const Error(ValidationFailure(FailureCode.senhaCurta));
}
