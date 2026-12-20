import '../../../../core/error/failures.dart';

String descreverFalhaParaModelo(Failure failure) {
  final a = failure.args;
  String arg(int i) => '${i < a.length ? a[i] : ''}';
  String tipo(int i) => switch (arg(i)) {
    'alimento' => 'alimento',
    'refeicao' => 'refeição',
    'exercicio' => 'exercício',
    final outro => outro,
  };
  return switch (failure.code) {
    FailureCode.informeChave => 'Informe "${arg(0)}".',
    FailureCode.precisaSerNumero => '"${arg(0)}" precisa ser um número.',
    FailureCode.deveFicarEntre =>
      '"${arg(0)}" deve ficar entre ${arg(1)} e ${arg(2)}.',
    FailureCode.naoAchei =>
      'Não achei ${tipo(0)} "${arg(1)}". Existem: ${arg(2)}.',
    FailureCode.maisDeUm =>
      'Há mais de um ${tipo(0)} parecido com "${arg(1)}": ${arg(2)}.',
    FailureCode.jaConcluida => '${arg(0)} já está concluída.',
    FailureCode.naoConcluida => '${arg(0)} não está concluída.',
    FailureCode.nomeAte30 => 'O nome pode ter até 30 letras.',
    FailureCode.unicaRefeicao => 'Não dá para excluir a única refeição.',
    FailureCode.jaTem => '${arg(0)} já tem ${arg(1)}.',
    FailureCode.naoTem => '${arg(0)} não tem ${arg(1)}.',
    FailureCode.jaCadastrado => '${arg(0)} já está cadastrado.',
    FailureCode.unidadeInvalida => 'Unidade deve ser g, ml ou unidade.',
    FailureCode.digaOQueMudar => 'Diga o que mudar na meta.',
    FailureCode.nomeOuRepeticaoLongos => 'Nome ou repetição longos demais.',
    FailureCode.treinoInexistente =>
      'Não existe treino ${arg(0)}. Há: ${arg(1)}.',
    FailureCode.propostaAntiga =>
      'Essa proposta é antiga e não pode mais ser aplicada.',
    FailureCode.naoPodeDesfazer => 'Essa mudança não pode ser desfeita.',
    FailureCode.ferramentaDesconhecida => 'Ferramenta desconhecida: ${arg(0)}.',
    FailureCode.ferramentaFalhou =>
      'A ferramenta falhou. Confira os argumentos.',
    FailureCode.alimentoSemVolume =>
      '${arg(0)} não tem volume medido. Cadastre-o com as fotos com a trena.',
    FailureCode.semColheres => 'Nenhuma colher cadastrada em Utensílios.',
    FailureCode.refeicaoNomeVazio => 'Dê um nome à refeição.',
    FailureCode.refeicaoNomeRepetido => 'Já existe uma refeição com esse nome.',
    _ => failure.debugMessage ?? failure.code.name,
  };
}
