enum FailureCode {
  networkUnavailable,
  unauthorized,
  serverError,
  serverStatus,
  cacheError,
  unexpected,
  emailInvalido,
  senhaCurta,
  refeicaoNomeVazio,
  refeicaoNomeRepetido,
  maquinaNomeVazio,
  maquinaNomeRepetida,
  iaSemChave,
  iaSemConexao,
  iaChaveInvalida,
  iaLimiteExcedido,
  iaSobrecarregado,
  iaFalhaDoServico,
  iaSemResposta,
  informeChave,
  precisaSerNumero,
  deveFicarEntre,
  naoAchei,
  maisDeUm,
  jaConcluida,
  naoConcluida,
  nomeAte30,
  unicaRefeicao,
  jaTem,
  naoTem,
  jaCadastrado,
  unidadeInvalida,
  digaOQueMudar,
  nomeOuRepeticaoLongos,
  treinoInexistente,
  propostaAntiga,
  naoPodeDesfazer,
  ferramentaDesconhecida,
  ferramentaFalhou,
  alimentoSemVolume,
  semColheres,
}

sealed class Failure {
  final FailureCode code;
  final String? debugMessage;
  final List<Object?> args;
  const Failure(this.code, {this.debugMessage, this.args = const []});
}

class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure({
    FailureCode code = FailureCode.serverError,
    this.statusCode,
    super.debugMessage,
    super.args,
  }) : super(code);
}

class CacheFailure extends Failure {
  const CacheFailure({super.debugMessage}) : super(FailureCode.cacheError);
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.debugMessage})
    : super(FailureCode.networkUnavailable);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.code, {super.args, super.debugMessage});
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.debugMessage}) : super(FailureCode.unexpected);
}
