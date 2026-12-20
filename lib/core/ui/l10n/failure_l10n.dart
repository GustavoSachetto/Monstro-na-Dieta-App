import '../../error/failures.dart';
import 'l10n.dart';

extension FailureL10n on Failure {
  String get localizada => localizar(textos);

  String localizar(AppLocalizations t) {
    String arg(int i) => '${i < args.length ? args[i] : ''}';
    String tipo(int i) => switch (arg(i)) {
      'alimento' => t.tipoAlimento,
      'refeicao' => t.tipoRefeicao,
      'exercicio' => t.tipoExercicio,
      final outro => outro,
    };
    return switch (code) {
      FailureCode.networkUnavailable => t.semConexaoInternet,
      FailureCode.unauthorized => t.tonhaoChaveInvalida,
      FailureCode.serverError => t.tonhaoFalha,
      FailureCode.serverStatus => t.tonhaoErroStatus(
        t.tonhaoFalha,
        args.isEmpty ? 0 : args.first as int,
      ),
      FailureCode.cacheError || FailureCode.unexpected => t.tonhaoFalha,
      FailureCode.emailInvalido => t.emailInvalido,
      FailureCode.senhaCurta => t.senhaCurta,
      FailureCode.refeicaoNomeVazio => t.deNomeARefeicao,
      FailureCode.refeicaoNomeRepetido => t.refeicaoRepetida,
      FailureCode.maquinaNomeVazio => t.deNomeAMaquina,
      FailureCode.maquinaNomeRepetida => t.maquinaRepetida,
      FailureCode.iaSemChave => t.tonhaoSemChave,
      FailureCode.iaSemConexao => t.tonhaoSemConexao,
      FailureCode.iaChaveInvalida => t.tonhaoChaveInvalida,
      FailureCode.iaLimiteExcedido => t.tonhaoLimite,
      FailureCode.iaSobrecarregado => t.tonhaoSobrecarregado,
      FailureCode.iaFalhaDoServico => t.tonhaoFalha,
      FailureCode.iaSemResposta => t.tonhaoSemResposta,
      FailureCode.informeChave => t.informeChave(arg(0)),
      FailureCode.precisaSerNumero => t.precisaSerNumero(arg(0)),
      FailureCode.deveFicarEntre => t.deveFicarEntre(arg(0), arg(1), arg(2)),
      FailureCode.naoAchei => t.naoAchei(tipo(0), arg(1), arg(2)),
      FailureCode.maisDeUm => t.maisDeUm(tipo(0), arg(1), arg(2)),
      FailureCode.jaConcluida => t.jaConcluida(arg(0)),
      FailureCode.naoConcluida => t.naoConcluida(arg(0)),
      FailureCode.nomeAte30 => t.nomeAte30,
      FailureCode.unicaRefeicao => t.unicaRefeicao,
      FailureCode.jaTem => t.jaTem(arg(0), arg(1)),
      FailureCode.naoTem => t.naoTem(arg(0), arg(1)),
      FailureCode.jaCadastrado => t.jaCadastrado(arg(0)),
      FailureCode.unidadeInvalida => t.unidadeInvalida,
      FailureCode.digaOQueMudar => t.digaOQueMudar,
      FailureCode.nomeOuRepeticaoLongos => t.nomeOuRepeticaoLongos,
      FailureCode.treinoInexistente => t.treinoInexistente(arg(0), arg(1)),
      FailureCode.propostaAntiga => t.propostaAntiga,
      FailureCode.naoPodeDesfazer => t.naoPodeDesfazer,
      FailureCode.ferramentaDesconhecida ||
      FailureCode.ferramentaFalhou ||
      FailureCode.alimentoSemVolume ||
      FailureCode.semColheres => t.naoAplicouMudanca,
    };
  }
}
