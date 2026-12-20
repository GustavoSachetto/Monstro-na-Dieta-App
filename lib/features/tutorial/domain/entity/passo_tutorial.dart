class PassoTutorial {
  const PassoTutorial(
    this.numero,
    this.aba, {
    this.conta = false,
    this.naTela = const [],
  });

  final int numero;
  final int aba;
  final bool conta;
  final List<(String, int, int)> naTela;

  List<(String, int, int)> get alvos => [('menu_$aba', 0, 1), ...naTela];
}

const passosDoTutorial = <PassoTutorial>[
  PassoTutorial(1, 4, conta: true, naTela: [('conta', 0, 1)]),
  PassoTutorial(2, 4, naTela: [('dieta', 0, 1)]),
  PassoTutorial(3, 3, naTela: [('novo', 0, 1)]),
  PassoTutorial(4, 1, naTela: [('novo', 0, 1)]),
  PassoTutorial(5, 0, naTela: [('editar', 0, 1)]),
  PassoTutorial(6, 2, naTela: [('editar', 0, 1), ('tonhao', 0, 1)]),
];
