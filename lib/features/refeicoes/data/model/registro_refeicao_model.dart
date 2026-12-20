import '../../../foto/data/model/foto_model.dart';
import '../../domain/entity/macros.dart';
import '../../domain/entity/registro_refeicao.dart';

class RegistroItemModel {
  final int? id;
  final int? registroRefeicaoId;
  final int? alimentoId;
  final String descricao;
  final double quantidade;
  final String unidade;
  final double kcal, proteina, carbo, gordura;

  const RegistroItemModel({
    this.id,
    this.registroRefeicaoId,
    this.alimentoId,
    required this.descricao,
    required this.quantidade,
    required this.unidade,
    required this.kcal,
    required this.proteina,
    required this.carbo,
    required this.gordura,
  });

  factory RegistroItemModel.fromMap(Map<String, Object?> i) =>
      RegistroItemModel(
        id: i['id'] as int,
        registroRefeicaoId: i['registro_refeicao_id'] as int,
        alimentoId: i['alimento_id'] as int?,
        descricao: i['descricao'] as String,
        quantidade: (i['quantidade'] as num).toDouble(),
        unidade: i['unidade'] as String,
        kcal: (i['kcal'] as num).toDouble(),
        proteina: (i['proteina_g'] as num).toDouble(),
        carbo: (i['carbo_g'] as num).toDouble(),
        gordura: (i['gordura_g'] as num).toDouble(),
      );

  Map<String, Object?> toMap(int registroId) => {
    'registro_refeicao_id': registroId,
    'alimento_id': alimentoId,
    'descricao': descricao,
    'quantidade': quantidade,
    'unidade': unidade,
    'kcal': kcal,
    'proteina_g': proteina,
    'carbo_g': carbo,
    'gordura_g': gordura,
  };

  RegistroItem toEntity() => RegistroItem(
    id: id,
    registroRefeicaoId: registroRefeicaoId,
    alimentoId: alimentoId,
    descricao: descricao,
    quantidade: quantidade,
    unidade: unidade,
    macros: Macros(
      kcal: kcal,
      proteina: proteina,
      carbo: carbo,
      gordura: gordura,
    ),
  );

  factory RegistroItemModel.fromEntity(RegistroItem e) => RegistroItemModel(
    id: e.id,
    registroRefeicaoId: e.registroRefeicaoId,
    alimentoId: e.alimentoId,
    descricao: e.descricao,
    quantidade: e.quantidade,
    unidade: e.unidade,
    kcal: e.macros.kcal,
    proteina: e.macros.proteina,
    carbo: e.macros.carbo,
    gordura: e.macros.gordura,
  );
}

class RegistroRefeicaoModel {
  final int? id;
  final int? diaId;
  final int? refeicaoId;
  final String nomeRefeicao;
  final String origem;
  final double kcalExtraTreino;
  final int? pesoTotalPratoG;
  final double kcal, proteina, carbo, gordura;
  final String concluidaEm;
  final List<RegistroItemModel> itens;
  final FotoModel? foto;

  const RegistroRefeicaoModel({
    this.id,
    this.diaId,
    this.refeicaoId,
    required this.nomeRefeicao,
    required this.origem,
    this.kcalExtraTreino = 0,
    this.pesoTotalPratoG,
    required this.kcal,
    required this.proteina,
    required this.carbo,
    required this.gordura,
    required this.concluidaEm,
    this.itens = const [],
    this.foto,
  });

  factory RegistroRefeicaoModel.fromMap(
    Map<String, Object?> l, {
    List<RegistroItemModel> itens = const [],
    FotoModel? foto,
  }) => RegistroRefeicaoModel(
    id: l['id'] as int,
    diaId: l['dia_id'] as int,
    refeicaoId: l['refeicao_id'] as int?,
    nomeRefeicao: l['nome_refeicao'] as String,
    origem: l['origem'] as String,
    kcalExtraTreino: (l['kcal_extra_treino'] as num).toDouble(),
    pesoTotalPratoG: l['peso_total_prato_g'] as int?,
    kcal: (l['kcal'] as num).toDouble(),
    proteina: (l['proteina_g'] as num).toDouble(),
    carbo: (l['carbo_g'] as num).toDouble(),
    gordura: (l['gordura_g'] as num).toDouble(),
    concluidaEm: l['concluida_em'] as String,
    itens: itens,
    foto: foto,
  );

  Map<String, Object?> toMap(int diaId) => {
    'dia_id': diaId,
    'refeicao_id': refeicaoId,
    'nome_refeicao': nomeRefeicao,
    'origem': origem,
    'kcal_extra_treino': kcalExtraTreino,
    'peso_total_prato_g': pesoTotalPratoG,
    'concluida_em': concluidaEm,
    'kcal': kcal,
    'proteina_g': proteina,
    'carbo_g': carbo,
    'gordura_g': gordura,
  };

  RegistroRefeicao toEntity() => RegistroRefeicao(
    id: id,
    diaId: diaId,
    refeicaoId: refeicaoId,
    nomeRefeicao: nomeRefeicao,
    origem: Origem.values.byName(origem),
    kcalExtraTreino: kcalExtraTreino,
    pesoTotalPratoG: pesoTotalPratoG,
    total: Macros(
      kcal: kcal,
      proteina: proteina,
      carbo: carbo,
      gordura: gordura,
    ),
    concluidaEm: DateTime.parse(concluidaEm),
    itens: [for (final i in itens) i.toEntity()],
    foto: foto?.toEntity(),
  );

  factory RegistroRefeicaoModel.fromEntity(RegistroRefeicao e) =>
      RegistroRefeicaoModel(
        id: e.id,
        diaId: e.diaId,
        refeicaoId: e.refeicaoId,
        nomeRefeicao: e.nomeRefeicao,
        origem: e.origem.name,
        kcalExtraTreino: e.kcalExtraTreino,
        pesoTotalPratoG: e.pesoTotalPratoG,
        kcal: e.total.kcal,
        proteina: e.total.proteina,
        carbo: e.total.carbo,
        gordura: e.total.gordura,
        concluidaEm: e.concluidaEm.toIso8601String(),
        itens: [for (final i in e.itens) RegistroItemModel.fromEntity(i)],
        foto: e.foto == null ? null : FotoModel.fromEntity(e.foto!),
      );
}
