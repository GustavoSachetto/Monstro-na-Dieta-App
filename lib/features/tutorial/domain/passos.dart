import '../../../core/l10n/l10n.dart';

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

List<PassoTutorial> get passosDoTutorial => [
  PassoTutorial(
    textos.guia1Titulo,
    textos.guia1Texto,
    4,
    conta: true,
    naTela: [('conta', 0, 1)],
  ),
  PassoTutorial(
    textos.guia2Titulo,
    textos.guia2Texto,
    4,
    naTela: [('dieta', 0, 1)],
  ),
  PassoTutorial(
    textos.guia3Titulo,
    textos.guia3Texto,
    3,
    naTela: [('novo', 0, 1)],
  ),
  PassoTutorial(
    textos.guia4Titulo,
    textos.guia4Texto,
    1,
    naTela: [('novo', 0, 1)],
  ),
  PassoTutorial(
    textos.guia5Titulo,
    textos.guia5Texto,
    0,
    naTela: [('editar', 0, 1)],
  ),
  PassoTutorial(
    textos.guia6Titulo,
    textos.guia6Texto,
    2,
    naTela: [('editar', 0, 1), ('tonhao', 0, 1)],
  ),
];

abstract interface class TutorialRepository {
  Future<bool> visto();
  Future<void> marcarVisto();
}
