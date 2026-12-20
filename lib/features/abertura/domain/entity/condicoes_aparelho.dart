const ramMinimaMb = 1800;
const armazenamentoLivreMinimoMb = 200;

enum ProblemaAparelho { semInternet, poucoEspaco, memoriaInsuficiente }

class CondicoesAparelho {
  const CondicoesAparelho({
    this.ramMb,
    this.livreMb,
    required this.temInternet,
  });

  final int? ramMb;
  final int? livreMb;
  final bool temInternet;

  bool get soFaltaInternet => !temInternet && problemas.length == 1;

  List<ProblemaAparelho> get problemas => [
    if (!temInternet) ProblemaAparelho.semInternet,
    if (livreMb != null && livreMb! < armazenamentoLivreMinimoMb)
      ProblemaAparelho.poucoEspaco,
    if (ramMb != null && ramMb! < ramMinimaMb)
      ProblemaAparelho.memoriaInsuficiente,
  ];
}
