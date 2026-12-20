import '../../../foto/domain/entity/foto.dart';
import 'macros.dart';

enum Origem { planejada, fora }

/// O que foi de fato comido: cópia dos valores, para o passado não mudar.
class RegistroRefeicao {
  const RegistroRefeicao({
    this.id,
    this.diaId,
    this.refeicaoId,
    required this.nomeRefeicao,
    required this.origem,
    this.kcalExtraTreino = 0,
    this.pesoTotalPratoG,
    required this.total,
    required this.concluidaEm,
    this.itens = const [],
    this.foto,
  });

  final int? id;
  final int? diaId;
  final int? refeicaoId;
  final String nomeRefeicao;
  final Origem origem;
  final double kcalExtraTreino;
  final int? pesoTotalPratoG;
  final Macros total;
  final DateTime concluidaEm;
  final List<RegistroItem> itens;
  final Foto? foto;
}

class RegistroItem {
  const RegistroItem({
    this.id,
    this.registroRefeicaoId,
    this.alimentoId,
    required this.descricao,
    required this.quantidade,
    required this.unidade,
    required this.macros,
  });

  final int? id;
  final int? registroRefeicaoId;
  final int? alimentoId;
  final String descricao;
  final double quantidade;
  final String unidade;
  final Macros macros;
}
