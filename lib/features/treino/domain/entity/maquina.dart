import '../../../foto/domain/entity/foto.dart';
import 'grupo_muscular.dart';

class Maquina {
  const Maquina({
    this.id,
    required this.usuarioId,
    required this.grupo,
    required this.nome,
    this.fotos = const [],
  });

  final int? id;
  final int usuarioId;
  final GrupoMuscular grupo;
  final String nome;
  final List<Foto> fotos;
}
