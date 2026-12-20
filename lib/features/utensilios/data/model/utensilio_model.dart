import '../../../foto/data/model/foto_model.dart';
import '../../domain/entity/utensilio.dart';

class UtensilioModel {
  final int? id;
  final int usuarioId;
  final String tipo;
  final String nome;
  final double comprimento, largura, altura, capacidadeMl;
  final List<FotoModel> fotos;

  const UtensilioModel({
    this.id,
    required this.usuarioId,
    required this.tipo,
    required this.nome,
    required this.comprimento,
    required this.largura,
    required this.altura,
    required this.capacidadeMl,
    this.fotos = const [],
  });

  factory UtensilioModel.fromMap(
    Map<String, Object?> l, {
    List<FotoModel> fotos = const [],
  }) => UtensilioModel(
    id: l['id'] as int,
    usuarioId: l['usuario_id'] as int,
    tipo: l['tipo'] as String,
    nome: l['nome'] as String,
    comprimento: (l['comprimento_cm'] as num).toDouble(),
    largura: (l['largura_cm'] as num).toDouble(),
    altura: (l['altura_cm'] as num).toDouble(),
    capacidadeMl: (l['capacidade_ml'] as num).toDouble(),
    fotos: fotos,
  );

  Map<String, Object?> toMap() => {
    'tipo': tipo,
    'nome': nome,
    'comprimento_cm': comprimento,
    'largura_cm': largura,
    'altura_cm': altura,
    'capacidade_ml': capacidadeMl,
  };

  Utensilio toEntity() => Utensilio(
    id: id,
    usuarioId: usuarioId,
    tipo: TipoUtensilio.values.byName(tipo),
    nome: nome,
    comprimento: comprimento,
    largura: largura,
    altura: altura,
    capacidadeMl: capacidadeMl,
    fotos: [for (final f in fotos) f.toEntity()],
  );

  factory UtensilioModel.fromEntity(Utensilio e) => UtensilioModel(
    id: e.id,
    usuarioId: e.usuarioId,
    tipo: e.tipo.name,
    nome: e.nome,
    comprimento: e.comprimento,
    largura: e.largura,
    altura: e.altura,
    capacidadeMl: e.capacidadeMl,
    fotos: [for (final f in e.fotos) FotoModel.fromEntity(f)],
  );
}
