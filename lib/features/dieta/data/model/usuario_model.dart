import '../../domain/entity/usuario.dart';

class UsuarioModel {
  final int id;
  final String nome;
  final String? email;
  final String sexo;
  final String dataNascimento;
  final String criadoEm;

  const UsuarioModel({
    required this.id,
    required this.nome,
    this.email,
    required this.sexo,
    required this.dataNascimento,
    required this.criadoEm,
  });

  factory UsuarioModel.fromMap(Map<String, Object?> l) => UsuarioModel(
    id: l['id'] as int,
    nome: l['nome'] as String,
    email: l['email'] as String?,
    sexo: l['sexo'] as String,
    dataNascimento: l['data_nascimento'] as String,
    criadoEm: l['criado_em'] as String,
  );

  Map<String, Object?> toMap() => {
    'nome': nome,
    'email': email,
    'sexo': sexo,
    'data_nascimento': dataNascimento.substring(0, 10),
  };

  Usuario toEntity() => Usuario(
    id: id,
    nome: nome,
    email: email,
    sexo: sexo,
    dataNascimento: DateTime.parse(dataNascimento),
    criadoEm: DateTime.parse(criadoEm),
  );

  factory UsuarioModel.fromEntity(Usuario e) => UsuarioModel(
    id: e.id,
    nome: e.nome,
    email: e.email,
    sexo: e.sexo,
    dataNascimento: e.dataNascimento.toIso8601String(),
    criadoEm: e.criadoEm.toIso8601String(),
  );
}
