/// Um passo do guia: a fala do Tonhão e a aba mostrada atrás dela.
class PassoTutorial {
  const PassoTutorial(
    this.titulo,
    this.texto,
    this.aba, {
    this.conta = false,
    this.naTela = const [],
  });

  final String titulo, texto;

  /// Posição no menu: 0 Treino, 1 Utensílios, 2 Refeições, 3 Alimentos, 4 Config.
  final int aba;

  /// Em Config, abre o lado "Conta" em vez de "Dieta".
  final bool conta;

  /// Pedaços da tela com seta, além da aba do menu: (nome, parte, de quantas).
  final List<(String, int, int)> naTela;

  List<(String, int, int)> get alvos => [('menu_$aba', 0, 1), ...naTela];
}

const passosDoTutorial = [
  PassoTutorial(
    'Primeiro: quem é você, monstro?',
    'Em Config, no lado Conta, informe nome, idade, sexo, altura, peso atual, '
        'peso objetivo e a data da avaliação. É com isso que a dieta é calculada.',
    4,
    conta: true,
    naTela: [('conta', 0, 1)],
  ),
  PassoTutorial(
    'Biotipo e meta',
    'Em Config, no lado Dieta, vá até Referência diária. Escolha o objetivo '
        '(ganho de massa, perda de gordura ou customizada) e o seu tipo de corpo: '
        'ectomorfo, mesomorfo ou endomorfo. As calorias mudam na hora.',
    4,
    naTela: [('dieta', 0, 1)],
  ),
  PassoTutorial(
    'Seus alimentos',
    'Em Alimentos, toque em Novo alimento para cadastrar o que você come. '
        'Confira os valores antes de salvar. Para mudar um, toque nele e em Editar.',
    3,
    naTela: [('novo', 0, 1)],
  ),
  PassoTutorial(
    'Recipientes e colheres',
    'Em Utensílios, cadastre seus potes, marmitas e colheres. Com eles dá para '
        'medir a comida em colheradas, sem balança toda hora.',
    1,
    naTela: [('novo', 0, 1)],
  ),
  PassoTutorial(
    'Treino, se você treina',
    'Em Treino ficam seus exercícios por dia, com exemplos. Toque em Editar para '
        'ajustar e marque o que fizer. Não treina? Pode seguir em frente.',
    0,
    naTela: [('editar', 0, 1)],
  ),
  PassoTutorial(
    'Refeições e eu, o Tonhão',
    'Em Refeições, toque num alimento para mudar a quantidade, use Editar para '
        'montar e ordenar, e Concluir quando comer. Precisando, me chame no '
        'botão redondo: tiro dúvidas e ajusto o app com você. Bora!',
    2,
    naTela: [('editar', 0, 1), ('tonhao', 0, 1)],
  ),
];

abstract interface class TutorialRepository {
  Future<bool> visto();
  Future<void> marcarVisto();
}
