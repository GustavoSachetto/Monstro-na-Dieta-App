/// Mínimos para abrir o app. A RAM tem folga porque um aparelho de "2 GB"
/// informa um pouco menos que isso.
const ramMinimaMb = 1800;
const armazenamentoLivreMinimoMb = 200;

/// Retrato do aparelho. O que não der para medir fica nulo e não bloqueia.
class CondicoesAparelho {
  const CondicoesAparelho({
    this.ramMb,
    this.livreMb,
    required this.temInternet,
  });

  final int? ramMb;
  final int? livreMb;
  final bool temInternet;

  /// O aparelho serve, só não há rede: dá para usar sem o que depende dela.
  bool get soFaltaInternet => !temInternet && problemas.length == 1;

  /// O que impede de continuar; vazio quando está tudo certo.
  List<String> get problemas => [
    if (!temInternet) 'Sem conexão com a internet.',
    if (livreMb != null && livreMb! < armazenamentoLivreMinimoMb)
      'Pouco espaço: libere pelo menos $armazenamentoLivreMinimoMb MB '
          '(há $livreMb MB).',
    if (ramMb != null && ramMb! < ramMinimaMb)
      'Memória insuficiente: o app precisa de um aparelho com 2 GB de RAM '
          'ou mais.',
  ];
}

abstract interface class VerificadorAparelho {
  Future<CondicoesAparelho> verificar();

  /// A internet responde agora?
  Future<bool> temInternet();

  /// Avisa quando o aparelho troca de rede.
  Stream<void> get mudancasDeRede;
}
