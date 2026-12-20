import '../../domain/entity/sessao.dart';

class SessaoModel {
  final int usuarioId;
  final String email;
  final String provedor;
  final String criadaEm;

  const SessaoModel({
    required this.usuarioId,
    required this.email,
    required this.provedor,
    required this.criadaEm,
  });

  factory SessaoModel.fromMap(Map<String, Object?> l) => SessaoModel(
    usuarioId: l['usuario_id'] as int,
    email: l['email'] as String,
    provedor: l['provedor'] as String,
    criadaEm: l['criada_em'] as String,
  );

  Map<String, Object?> toMap() => {
    'usuario_id': usuarioId,
    'email': email,
    'provedor': provedor,
    'criada_em': criadaEm,
  };

  Sessao toEntity() => Sessao(
    usuarioId: usuarioId,
    email: email,
    provedor: Provedor.values.byName(provedor),
    criadaEm: DateTime.parse(criadaEm),
  );
}
