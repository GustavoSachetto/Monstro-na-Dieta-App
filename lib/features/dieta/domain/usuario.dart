class Usuario {
  const Usuario({
    required this.id,
    required this.nome,
    this.email,
    required this.sexo,
    required this.dataNascimento,
    required this.criadoEm,
  });

  final int id;
  final String nome;
  final String? email;

  /// 'M' ou 'F'.
  final String sexo;
  final DateTime dataNascimento;
  final DateTime criadoEm;

  Usuario copiar({String? nome, String? sexo, DateTime? dataNascimento}) =>
      Usuario(
        id: id,
        nome: nome ?? this.nome,
        email: email,
        sexo: sexo ?? this.sexo,
        dataNascimento: dataNascimento ?? this.dataNascimento,
        criadoEm: criadoEm,
      );
}
